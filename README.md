# AeroRacer — Vehicle Engineering Simulator

AeroRacer is a vehicle engineering and racing simulation platform built in Godot that connects vehicle setup decisions to measurable changes in acceleration, braking, cornering, aerodynamics, and lap performance.

The project combines custom vehicle dynamics, aerodynamic simulation, automated engineering tests, telemetry analysis, AI-driven benchmarking, and setup optimization tools into a single engineering-focused simulator.

> AeroRacer was developed to explore how changes in vehicle design affect real performance rather than simply modifying cosmetic statistics.

<!-- Replace with your best project screenshot -->
![AeroRacer](docs/images/aeroracer-hero.png)

---

## Overview

AeroRacer began as a racing simulation and evolved into a vehicle engineering platform designed around experimentation, measurement, and validation.

Users can modify major vehicle systems including aerodynamics, tires, suspension, drivetrain, engine, and chassis characteristics. These setup changes directly affect the vehicle's simulated physics and can be evaluated using controlled engineering tests, benchmark races, telemetry, and historical comparison tools.

The project is designed around observable engineering tradeoffs.

For example:

- An acceleration-focused setup sacrifices top speed for stronger launches and corner exits.
- A grip-focused setup prioritizes lateral acceleration and braking performance.
- A velocity-focused setup reduces drag and targets maximum straight-line speed.
- A balanced setup provides competitive all-around performance without specializing in one area.

The simulation is supported by an Engineering Test Lab that allows repeatable testing without driver variability.

---

# Key Features

## Vehicle Dynamics

AeroRacer uses a custom force-based vehicle model rather than directly assigning vehicle acceleration or cornering performance.

The simulation includes:

- Force-based longitudinal acceleration
- Traction-limited drive force
- Grip-limited cornering
- Combined longitudinal and lateral tire loading
- Friction-circle behavior
- Speed-sensitive steering
- Lateral velocity and slip behavior
- Aerodynamic drag
- Aerodynamic downforce
- Wind effects
- Longitudinal weight transfer
- Lateral weight transfer
- Tire load sensitivity
- Vehicle mass effects
- Weight distribution
- Aerodynamic balance
- Ride-height influence on center-of-gravity behavior
- Rolling resistance
- Drivetrain efficiency

Vehicle behavior is calculated from the active vehicle configuration, meaning engineering setup changes directly influence the simulated car.

---

## Vehicle Setup System

The Garage acts as the central vehicle configuration interface.

Users can modify:

### Aerodynamics

- Front wing angle
- Rear wing angle
- Drag characteristics
- Downforce characteristics
- Front/rear aerodynamic balance

### Engine

- Engine power
- Engine mass
- Performance characteristics

### Gearbox

- Gear ratio
- Acceleration bias
- Top-speed bias
- Shift efficiency

### Tires

- Tire width
- Tire pressure
- Tire grip
- Rolling resistance
- Camber

### Suspension

- Ride height
- Spring stiffness
- Damping

### Body / Chassis

- Vehicle mass
- Weight distribution
- Chassis-related parameters

Several predefined vehicle configurations are also available:

- Balanced
- Acceleration
- Grip
- Velocity

Each preset represents a different engineering philosophy and produces measurably different behavior.

---

# Engineering Test Lab

The Engineering Test Lab provides repeatable controlled testing of vehicle setups.

Instead of relying entirely on human driving performance, the Test Lab evaluates vehicle behavior using automated simulations.

The Test Lab currently includes:

- Straight-Line Acceleration Test
- Skidpad / Constant-Radius Cornering Test
- Braking Performance Test
- Quick Simulation
- Automated setup parameter sweeps
- Historical test logging
- Same-test comparison
- Engineering diagnosis
- Setup recommendations
- Apply Suggested Setup functionality
- Correlation analysis
- Regression / scatter graphs
- Run trend graphs
- CSV data export

The basic engineering workflow is:

```text
Configure Vehicle
        ↓
Run Controlled Test
        ↓
Record Performance
        ↓
Compare Results
        ↓
Analyze Engineering Tradeoffs
        ↓
Modify Setup
        ↓
Retest
