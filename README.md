# Water Quality Monitoring on Blockchain 🌊

A comprehensive smart contract built on the Stacks blockchain for decentralized water quality monitoring and management.

## Overview 📋

This smart contract enables transparent, immutable tracking of water quality data from multiple monitoring stations. It provides a decentralized solution for environmental monitoring with built-in access control, data validation, and alert management.

## Features ⭐

- **🏭 Monitoring Station Management**: Create and manage water quality monitoring stations
- **📊 Water Quality Recording**: Record comprehensive water quality parameters
- **👥 Access Control**: Multi-level permission system with station operators
- **✅ Data Validation**: Built-in validation for water quality parameters
- **🚨 Alert System**: Create and manage water quality alerts with severity levels
- **🔒 Security**: Owner-controlled contract activation and validation system

## Contract Functions 🛠️

### Public Functions

#### Station Management
- `create-monitoring-station(name, location)` - Create a new monitoring station
- `add-station-operator(station-id, operator)` - Add authorized operators to a station
- `deactivate-station(station-id)` - Deactivate a monitoring station
- `reactivate-station(station-id)` - Reactivate a monitoring station

#### Data Recording
- `record-water-quality(station-id, ph, dissolved-oxygen, turbidity, temperature, conductivity)` - Record water quality measurements
- `validate-reading(reading-id)` - Validate a water quality reading (contract owner only)

#### Alert Management
- `create-quality-alert(station-id, alert-type, severity, description)` - Create water quality alerts
- `resolve-alert(station-id, alert-id)` - Resolve existing alerts

#### Administrative
- `toggle-contract(enabled)` - Enable/disable contract functionality (owner only)

### Read-Only Functions

- `get-station-info(station-id)` - Get station information
- `get-reading(reading-id)` - Get water quality reading data
- `get-alert(station-id, alert-id)` - Get alert information
- `is-operator-authorized(station-id, operator)` - Check operator authorization
- `get-contract-info()` - Get contract status and metadata
- `get-station-count()` - Get total number of stations
- `get-reading-count()` - Get total number of readings

## Data Structures 📂

### Monitoring Station
```clarity
{
  name: string-ascii 64,
  location: string-ascii 128,
  owner: principal,
  active: bool,
  created-at: uint
}
```

### Water Quality Reading
```clarity
{
  station-id: uint,
  ph-level: uint,          // pH level (0-1400, representing 0.0-14.0)
  dissolved-oxygen: uint,   // mg/L (0-2000, representing 0.0-20.0)
  turbidity: uint,         // NTU (0-500)
  temperature: uint,       // Celsius
  conductivity: uint,      // μS/cm
  recorded-by: principal,
  timestamp: uint,
  validated: bool
}
```

### Quality Alert
```clarity
{
  alert-type: string-ascii 32,
  severity: uint,          // 1-5 (1=low, 5=critical)
  description: string-ascii 256,
  triggered-at: uint,
  resolved: bool
}
```

## Usage Examples 💡

### Creating a Monitoring Station
```bash
clarinet console
>> (contract-call? .Water-Quality-Monitoring-on-Blockchain create-monitoring-station "River Station Alpha" "Mississippi River, Mile 450")
```

### Recording Water Quality Data
```bash
>> (contract-call? .Water-Quality-Monitoring-on-Blockchain record-water-quality u1 u750 u850 u120 u250 u350)
```

### Creating an Alert
```bash
>> (contract-call? .Water-Quality-Monitoring-on-Blockchain create-quality-alert u1 "High Turbidity" u3 "Turbidity levels exceed normal range")
```

## Parameter Ranges 📏

- **pH Level**: 0-1400 (representing 0.0-14.0 pH)
- **Dissolved Oxygen**: 0-2000 (representing 0.0-20.0 mg/L)
- **Turbidity**: 0-500 NTU
- **Temperature**: Any positive integer (Celsius)
- **Conductivity**: Any positive integer (μS/cm)
- **Alert Severity**: 1-5 (1=Low, 2=Medium, 3=High, 4=Very High, 5=Critical)

## Error Codes ❌

- `u400` - Invalid parameters
- `u401` - Unauthorized access
- `u404` - Resource not found
- `u409` - Resource already exists
- `u410` - Station inactive

## Development Setup 🚀

1. **Prerequisites**: Install Clarinet
```bash
npm install -g @hirosystems/clarinet-cli
```

2. **Clone and Setup**:
```bash
git clone https://github.com/username/Water-Quality-Monitoring-on-Blockchain
cd Water-Quality-Monitoring-on-Blockchain
```

3. **Check Contract**:
```bash
clarinet check
```

4. **Run Tests**:
```bash
npm install
npm test
```

## Testing 🧪

The contract includes comprehensive validation:
- ✅ Parameter range validation
- ✅ Access control checks
- ✅ Station status verification
- ✅ Data integrity controls

## Security Features 🔐

- **Role-based Access**: Contract owner, station owners, and operators
- **Input Validation**: All parameters validated before storage
- **State Management**: Stations can be activated/deactivated
- **Emergency Controls**: Contract can be disabled by owner

## Use Cases 🌍

- **Environmental Monitoring**: River, lake, and groundwater quality tracking
- **Industrial Compliance**: Factory discharge monitoring
- **Municipal Water**: City water supply quality assurance
- **Research**: Academic and scientific water quality studies
- **Regulatory Reporting**: Automated compliance reporting

## Contributing 🤝

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License 📄

This project is licensed under the MIT License - see the LICENSE file for details.

## Contact 📧

Project maintainer: Your Name - your.email@example.com

Project Link: [https://github.com/username/Water-Quality-Monitoring-on-Blockchain](https://github.com/username/Water-Quality-Monitoring-on-Blockchain)

---

Built with ❤️ for environmental sustainability and blockchain transparency.
