(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED u401)
(define-constant ERR_NOT_FOUND u404)
(define-constant ERR_INVALID_PARAMS u400)
(define-constant ERR_ALREADY_EXISTS u409)
(define-constant ERR_STATION_INACTIVE u410)

(define-data-var next-station-id uint u1)
(define-data-var next-reading-id uint u1)
(define-data-var next-alert-id uint u1)
(define-data-var contract-enabled bool true)

(define-map monitoring-stations
    { station-id: uint }
    {
        name: (string-ascii 64),
        location: (string-ascii 128),
        owner: principal,
        active: bool,
        created-at: uint,
    }
)

(define-map water-quality-readings
    { reading-id: uint }
    {
        station-id: uint,
        ph-level: uint,
        dissolved-oxygen: uint,
        turbidity: uint,
        temperature: uint,
        conductivity: uint,
        recorded-by: principal,
        timestamp: uint,
        validated: bool,
    }
)

(define-map station-operators
    {
        station-id: uint,
        operator: principal,
    }
    { authorized: bool }
)

(define-map quality-alerts
    {
        station-id: uint,
        alert-id: uint,
    }
    {
        alert-type: (string-ascii 32),
        severity: uint,
        description: (string-ascii 256),
        triggered-at: uint,
        resolved: bool,
    }
)

(define-private (is-contract-owner)
    (is-eq tx-sender CONTRACT_OWNER)
)

(define-private (is-station-operator (station-id uint))
    (default-to false
        (get authorized
            (map-get? station-operators {
                station-id: station-id,
                operator: tx-sender,
            })
        ))
)

(define-private (station-exists (station-id uint))
    (is-some (map-get? monitoring-stations { station-id: station-id }))
)

(define-private (is-station-active (station-id uint))
    (match (map-get? monitoring-stations { station-id: station-id })
        station (get active station)
        false
    )
)

(define-private (validate-water-quality
        (ph uint)
        (oxygen uint)
        (turbidity uint)
        (temperature uint)
        (conductivity uint)
    )
    (and
        (and (>= ph u0) (<= ph u1400))
        (and (>= oxygen u0) (<= oxygen u2000))
        (and (>= turbidity u0) (<= turbidity u500))
        (and (>= temperature u0) (<= temperature u5000))
        (and (>= conductivity u0) (<= conductivity u10000))
    )
)

(define-public (create-monitoring-station
        (name (string-ascii 64))
        (location (string-ascii 128))
    )
    (let (
            (station-id (var-get next-station-id))
            (current-height stacks-block-height)
        )
        (asserts! (var-get contract-enabled) (err ERR_UNAUTHORIZED))
        (asserts! (> (len name) u0) (err ERR_INVALID_PARAMS))
        (asserts! (> (len location) u0) (err ERR_INVALID_PARAMS))

        (map-set monitoring-stations { station-id: station-id } {
            name: name,
            location: location,
            owner: tx-sender,
            active: true,
            created-at: current-height,
        })

        (map-set station-operators {
            station-id: station-id,
            operator: tx-sender,
        } { authorized: true }
        )

        (var-set next-station-id (+ station-id u1))
        (ok station-id)
    )
)

(define-public (add-station-operator
        (station-id uint)
        (operator principal)
    )
    (let ((station (unwrap! (map-get? monitoring-stations { station-id: station-id })
            (err ERR_NOT_FOUND)
        )))
        (asserts! (is-eq tx-sender (get owner station)) (err ERR_UNAUTHORIZED))
        (asserts! (get active station) (err ERR_STATION_INACTIVE))

        (map-set station-operators {
            station-id: station-id,
            operator: operator,
        } { authorized: true }
        )
        (ok true)
    )
)

(define-public (remove-station-operator
        (station-id uint)
        (operator principal)
    )
    (let ((station (unwrap! (map-get? monitoring-stations { station-id: station-id })
            (err ERR_NOT_FOUND)
        )))
        (asserts! (is-eq tx-sender (get owner station)) (err ERR_UNAUTHORIZED))
        (asserts! (not (is-eq operator (get owner station)))
            (err ERR_UNAUTHORIZED)
        )

        (map-set station-operators {
            station-id: station-id,
            operator: operator,
        } { authorized: false }
        )
        (ok true)
    )
)

(define-public (record-water-quality
        (station-id uint)
        (ph uint)
        (dissolved-oxygen uint)
        (turbidity uint)
        (temperature uint)
        (conductivity uint)
    )
    (let (
            (reading-id (var-get next-reading-id))
            (current-height stacks-block-height)
        )
        (asserts! (var-get contract-enabled) (err ERR_UNAUTHORIZED))
        (asserts! (station-exists station-id) (err ERR_NOT_FOUND))
        (asserts! (is-station-active station-id) (err ERR_STATION_INACTIVE))
        (asserts! (or (is-station-operator station-id) (is-contract-owner))
            (err ERR_UNAUTHORIZED)
        )
        (asserts!
            (validate-water-quality ph dissolved-oxygen turbidity temperature
                conductivity
            )
            (err ERR_INVALID_PARAMS)
        )

        (map-set water-quality-readings { reading-id: reading-id } {
            station-id: station-id,
            ph-level: ph,
            dissolved-oxygen: dissolved-oxygen,
            turbidity: turbidity,
            temperature: temperature,
            conductivity: conductivity,
            recorded-by: tx-sender,
            timestamp: current-height,
            validated: false,
        })

        (var-set next-reading-id (+ reading-id u1))
        (ok reading-id)
    )
)

(define-public (validate-reading (reading-id uint))
    (let ((reading (unwrap! (map-get? water-quality-readings { reading-id: reading-id })
            (err ERR_NOT_FOUND)
        )))
        (asserts! (is-contract-owner) (err ERR_UNAUTHORIZED))

        (map-set water-quality-readings { reading-id: reading-id }
            (merge reading { validated: true })
        )
        (ok true)
    )
)

(define-public (deactivate-station (station-id uint))
    (let ((station (unwrap! (map-get? monitoring-stations { station-id: station-id })
            (err ERR_NOT_FOUND)
        )))
        (asserts! (or (is-eq tx-sender (get owner station)) (is-contract-owner))
            (err ERR_UNAUTHORIZED)
        )

        (map-set monitoring-stations { station-id: station-id }
            (merge station { active: false })
        )
        (ok true)
    )
)

(define-public (reactivate-station (station-id uint))
    (let ((station (unwrap! (map-get? monitoring-stations { station-id: station-id })
            (err ERR_NOT_FOUND)
        )))
        (asserts! (or (is-eq tx-sender (get owner station)) (is-contract-owner))
            (err ERR_UNAUTHORIZED)
        )

        (map-set monitoring-stations { station-id: station-id }
            (merge station { active: true })
        )
        (ok true)
    )
)

(define-public (create-quality-alert
        (station-id uint)
        (alert-type (string-ascii 32))
        (severity uint)
        (description (string-ascii 256))
    )
    (let (
            (current-height stacks-block-height)
            (alert-id (var-get next-alert-id))
        )
        (asserts! (station-exists station-id) (err ERR_NOT_FOUND))
        (asserts! (or (is-station-operator station-id) (is-contract-owner))
            (err ERR_UNAUTHORIZED)
        )
        (asserts! (and (>= severity u1) (<= severity u5))
            (err ERR_INVALID_PARAMS)
        )
        (asserts! (> (len alert-type) u0) (err ERR_INVALID_PARAMS))
        (asserts! (> (len description) u0) (err ERR_INVALID_PARAMS))

        (map-set quality-alerts {
            station-id: station-id,
            alert-id: alert-id,
        } {
            alert-type: alert-type,
            severity: severity,
            description: description,
            triggered-at: current-height,
            resolved: false,
        })
        (var-set next-alert-id (+ alert-id u1))
        (ok alert-id)
    )
)

(define-public (resolve-alert
        (station-id uint)
        (alert-id uint)
    )
    (let ((alert (unwrap!
            (map-get? quality-alerts {
                station-id: station-id,
                alert-id: alert-id,
            })
            (err ERR_NOT_FOUND)
        )))
        (asserts! (or (is-station-operator station-id) (is-contract-owner))
            (err ERR_UNAUTHORIZED)
        )

        (map-set quality-alerts {
            station-id: station-id,
            alert-id: alert-id,
        }
            (merge alert { resolved: true })
        )
        (ok true)
    )
)

(define-public (toggle-contract (enabled bool))
    (begin
        (asserts! (is-contract-owner) (err ERR_UNAUTHORIZED))
        (var-set contract-enabled enabled)
        (ok enabled)
    )
)

(define-read-only (get-station-info (station-id uint))
    (map-get? monitoring-stations { station-id: station-id })
)

(define-read-only (get-reading (reading-id uint))
    (map-get? water-quality-readings { reading-id: reading-id })
)

(define-read-only (get-alert
        (station-id uint)
        (alert-id uint)
    )
    (map-get? quality-alerts {
        station-id: station-id,
        alert-id: alert-id,
    })
)

(define-read-only (is-operator-authorized
        (station-id uint)
        (operator principal)
    )
    (default-to false
        (get authorized
            (map-get? station-operators {
                station-id: station-id,
                operator: operator,
            })
        ))
)

(define-read-only (get-contract-info)
    {
        contract-owner: CONTRACT_OWNER,
        contract-enabled: (var-get contract-enabled),
        next-station-id: (var-get next-station-id),
        next-reading-id: (var-get next-reading-id),
        current-block: stacks-block-height,
    }
)

(define-read-only (get-station-count)
    (- (var-get next-station-id) u1)
)

(define-read-only (get-reading-count)
    (- (var-get next-reading-id) u1)
)

(define-map thr-thresholds
    {
        station-id: uint,
        param: (string-ascii 32),
    }
    {
        min: uint,
        max: uint,
    }
)

(define-public (thr-set-threshold
        (station-id uint)
        (param (string-ascii 32))
        (min uint)
        (max uint)
    )
    (begin
        (asserts! (< min max) (err u400))
        (map-set thr-thresholds {
            station-id: station-id,
            param: param,
        } {
            min: min,
            max: max,
        })
        (print {
            event: "threshold-set",
            station-id: station-id,
            param: param,
            min: min,
            max: max,
            block: stacks-block-height,
        })
        (ok true)
    )
)

(define-read-only (thr-get-threshold
        (station-id uint)
        (param (string-ascii 32))
    )
    (default-to {
        min: u0,
        max: u0,
    }
        (map-get? thr-thresholds {
            station-id: station-id,
            param: param,
        })
    )
)

(define-public (thr-clear-threshold
        (station-id uint)
        (param (string-ascii 32))
    )
    (begin
        (map-delete thr-thresholds {
            station-id: station-id,
            param: param,
        })
        (print {
            event: "threshold-cleared",
            station-id: station-id,
            param: param,
            block: stacks-block-height,
        })
        (ok true)
    )
)

(define-public (thr-check-reading
        (station-id uint)
        (param (string-ascii 32))
        (value uint)
    )
    (let ((thr (map-get? thr-thresholds {
            station-id: station-id,
            param: param,
        })))
        (match thr
            some-thr (let (
                    (thr-min (get min some-thr))
                    (thr-max (get max some-thr))
                )
                (if (or (< value thr-min) (> value thr-max))
                    (begin
                        (print {
                            event: "threshold-breach",
                            station-id: station-id,
                            param: param,
                            value: value,
                            min: thr-min,
                            max: thr-max,
                            block: stacks-block-height,
                        })
                        (ok true)
                    )
                    (ok false)
                )
            )
            (ok false)
        )
    )
)
