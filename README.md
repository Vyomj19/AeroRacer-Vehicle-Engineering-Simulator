# AeroRacer — Vehicle Engineering Simulator

AeroRacer is a vehicle engineering and racing simulation platform built in Godot that connects vehicle design decisions to measurable changes in acceleration, braking, cornering, aerodynamics, and lap performance.

The project combines a custom force-based vehicle dynamics model, an interactive 3D wind tunnel, configurable vehicle systems, automated engineering tests, telemetry analysis, setup optimization tools, and AI-driven benchmarking into a single simulation platform.

Rather than treating vehicle upgrades as simple stat modifiers, AeroRacer calculates vehicle behavior using physics models derived from standard engineering relationships for forces such as aerodynamic drag, downforce, tire traction, rolling resistance, weight transfer, and lateral acceleration.

![AeroRacer Garage](docs/images/Garage_scene.png)

---

## Overview

AeroRacer began as a racing simulation and evolved into a vehicle engineering platform focused on experimentation, measurement, and validation.

Users can modify major vehicle systems including:

- Aerodynamics
- Engine
- Gearbox
- Tires
- Suspension
- Body and chassis characteristics

These changes directly affect the simulated vehicle.

The same vehicle configuration used in the Garage feeds into the race physics, controlled Engineering Test Lab simulations, AI benchmark system, and aerodynamic calculations.

This creates a connected engineering workflow:

```text
Design Vehicle
      ↓
Configure Components
      ↓
Evaluate Aerodynamics
      ↓
Run Controlled Tests
      ↓
Race Vehicle
      ↓
Collect Telemetry
      ↓
Compare Results
      ↓
Modify Setup
```

The goal is to make engineering tradeoffs observable.

An acceleration-focused setup may dominate launches and corner exits.

A grip-focused setup may generate stronger braking and cornering performance.

A low-drag velocity setup may sacrifice handling in exchange for a higher maximum speed.

A balanced setup attempts to remain competitive across all categories without specializing in one.

---

# Garage and Vehicle Configuration

The Garage acts as the central vehicle configuration interface.

From the Garage, the user can modify individual vehicle systems and immediately change the engineering characteristics of the active car.

![AeroRacer Garage](docs/images/Garage_scene.png)

## Aerodynamics

The aerodynamic setup includes parameters such as:

- Front wing angle
- Rear wing angle
- Drag characteristics
- Downforce characteristics
- Front and rear aerodynamic balance

Aerodynamic configuration can be evaluated in the 3D wind tunnel before being used by the vehicle physics model.

## Engine

Engine parameters influence:

- Engine power
- Vehicle acceleration
- Engine mass
- Power-to-weight behavior

## Gearbox

The gearbox system includes:

- Gear ratio
- Acceleration bias
- Top-speed bias
- Shift efficiency

Gearbox configuration creates direct tradeoffs between acceleration and maximum speed.

## Tires

Tire configuration includes:

- Tire width
- Tire pressure
- Tire grip
- Rolling resistance
- Camber

Tire characteristics influence traction, braking, and lateral cornering performance.

## Suspension

Suspension configuration includes:

- Ride height
- Spring stiffness
- Damping

Ride height also contributes to the center-of-gravity height used by the weight-transfer model.

## Body and Chassis

Body and chassis characteristics influence:

- Vehicle mass
- Weight distribution
- Overall vehicle response

AeroRacer uses the complete mass of the configured vehicle when performing physics calculations and controlled engineering tests.

---

# Vehicle Presets

AeroRacer includes four primary engineering presets:

- Balanced
- Acceleration
- Grip
- Velocity

Each preset represents a different engineering philosophy.

The presets do not simply change displayed statistics. Their configurations are passed into the same vehicle dynamics calculations used during controlled tests and racing.

This allows each setup to produce different behavior through its actual engineering characteristics.

---

# Vehicle Physics

AeroRacer uses a custom force-based vehicle dynamics model.

Instead of directly assigning acceleration or cornering speeds, the simulator calculates vehicle response from the forces acting on the car.

Major systems include:

- Engine drive force
- Traction-limited acceleration
- Aerodynamic drag
- Aerodynamic downforce
- Rolling resistance
- Braking force
- Tire friction limits
- Grip-limited cornering
- Combined longitudinal and lateral tire loading
- Weight transfer
- Tire load sensitivity
- Vehicle mass
- Weight distribution
- Aerodynamic balance
- Wind effects

The physics model is based on standard vehicle dynamics relationships.

For example, aerodynamic drag is calculated from vehicle speed, air density, and drag area:

```text
F_drag = 0.5 × ρ × CdA × v²
```

Aerodynamic downforce follows the same velocity-squared relationship:

```text
F_downforce = 0.5 × ρ × ClA × v²
```

Longitudinal vehicle acceleration is determined from the net force acting on the vehicle:

```text
a = F_net / m
```

Cornering behavior is constrained by available lateral tire force and the relationship between velocity, turn radius, and lateral acceleration:

```text
a_lateral = v² / r
```

These systems are combined rather than operating independently.

For example, a tire using a large portion of its available grip for acceleration or braking has less remaining capacity available for cornering.

---

# Traction and Friction-Circle Behavior

AeroRacer models combined tire loading using a friction-circle-style approach.

Available tire grip must be shared between:

- Acceleration
- Braking
- Cornering

This prevents the vehicle from simultaneously using maximum longitudinal and maximum lateral grip.

As longitudinal tire usage increases, the remaining lateral grip decreases.

This produces more meaningful differences between power, grip, braking, and vehicle setup choices.

---

# Weight Transfer

The simulation includes basic longitudinal and lateral weight transfer.

During acceleration, load transfers toward the rear axle.

During braking, load transfers toward the front axle.

During cornering, load shifts between the inside and outside tires.

The model considers factors including:

- Vehicle mass
- Longitudinal acceleration
- Lateral acceleration
- Center-of-gravity height
- Wheelbase
- Track width
- Static weight distribution
- Aerodynamic loading

Ride height also influences the effective center-of-gravity height used by the simulation.

Weight transfer affects the load carried by individual tires and axles, which then influences available traction.

---

# Tire Load Sensitivity

AeroRacer also models tire load sensitivity.

Real tires do not generate grip perfectly proportional to vertical load.

As load becomes increasingly uneven between tires, total available grip can decrease slightly.

The simulation uses this effect to influence:

- Acceleration traction
- Braking traction
- Cornering performance

This allows weight transfer to affect total vehicle capability rather than simply moving an unchanged amount of grip from one tire to another.

---

# Racing Simulation

The race scene uses the configured vehicle's engineering data and the shared vehicle dynamics system to determine how the car behaves on track.

The active `CarDesign` provides the complete vehicle configuration.

The race physics then uses shared calculations from `VehicleDynamics` to determine factors such as:

- Drive force
- Acceleration
- Drag
- Downforce
- Tire traction
- Grip usage
- Cornering limits
- Weight transfer
- Tire-load sensitivity

This means changes made in the Garage are reflected in actual on-track behavior.

A higher-drag configuration can lose straight-line speed.

A high-downforce configuration can gain cornering capability at higher speeds.

A lighter vehicle can accelerate differently from a heavier vehicle.

A grip-focused tire setup can improve braking and lateral acceleration.

The racing portion of AeroRacer is therefore used as a complete-system test of the engineering model rather than functioning independently from it.

---

# 3D Wind Tunnel

AeroRacer includes a dedicated interactive 3D wind tunnel scene for evaluating vehicle aerodynamic configurations.

![AeroRacer Wind Tunnel](docs/images/Wind_tunnel.png)

The wind tunnel includes:

- 3D vehicle visualization
- Airflow visualization
- Front wing configuration
- Rear wing configuration
- Drag calculations
- Downforce calculations
- Aerodynamic efficiency
- Front/rear aerodynamic balance

The wind tunnel is connected to the rest of the vehicle simulation.

Aerodynamic results generated by the active vehicle configuration are saved and used by the race physics model.

This creates a direct relationship between aerodynamic setup and vehicle behavior:

```text
Wing Configuration
        ↓
Wind Tunnel Evaluation
        ↓
Drag / Downforce Characteristics
        ↓
Vehicle Physics
        ↓
Race Performance
```

Increasing aerodynamic loading can improve high-speed cornering while also increasing drag.

Reducing drag can increase straight-line speed while potentially reducing available aerodynamic grip.

The wind tunnel is a custom aerodynamic engineering simulation and visualization tool. It is not intended to represent full computational fluid dynamics (CFD).

---

# Engineering Test Lab

The Engineering Test Lab provides repeatable controlled testing of vehicle configurations.

![AeroRacer Engineering Test Lab](docs/images/Engineering_lab.png)

Instead of relying entirely on human driving performance, the Test Lab runs automated engineering simulations that allow different configurations to be compared under consistent conditions.

The Engineering Test Lab includes:

- Straight-Line Acceleration Test
- Skidpad / Constant-Radius Cornering Test
- Braking Performance Test
- Quick Simulation
- Historical test logging
- Same-test comparison
- Run trend graphs
- Correlation analysis
- Regression / scatter graphs
- Automated parameter sweeps
- Engineering diagnosis
- Setup recommendations
- Apply Suggested Setup functionality
- CSV data export

The Test Lab uses the same vehicle design data used by the rest of AeroRacer.

This allows vehicle configurations to be evaluated using measurable results rather than subjective driving feel alone.

---

# Straight-Line Acceleration Test

The Straight-Line Test simulates the configured vehicle accelerating from rest.

The test records metrics including:

- 0–60 km/h
- 0–100 km/h
- 0–160 km/h
- Distance required to reach target speeds
- Maximum acceleration
- Maximum speed reached

The simulation accounts for factors including:

- Engine power
- Vehicle mass
- Gearbox configuration
- Tire traction
- Rear-axle load
- Longitudinal weight transfer
- Aerodynamic drag
- Rolling resistance

---

# Skidpad / Cornering Test

The Skidpad Test evaluates the vehicle in a controlled constant-radius corner.

The test measures:

- Maximum sustainable cornering speed
- Maximum lateral acceleration
- Grip usage
- Downforce
- Available lateral tire force
- Handling characteristics
- Cornering score

The test includes the effects of:

- Tire grip
- Vehicle mass
- Aerodynamic downforce
- Lateral weight transfer
- Tire load sensitivity
- Suspension setup

This provides a repeatable way to compare handling-focused configurations.

---

# Braking Performance Test

The Braking Test evaluates controlled stopping performance.

The test includes:

- 100–0 km/h braking
- 160–0 km/h braking
- Stopping distance
- Braking time
- Peak braking G
- Tire grip usage
- Brake stability

Braking performance is influenced by:

- Tire grip
- Vehicle mass
- Aerodynamic loading
- Aerodynamic drag
- Longitudinal weight transfer
- Front/rear axle loading

---

# Controlled Engineering Validation

The four primary vehicle presets were tested using the same controlled Engineering Test Lab procedures.

The following results use the final vehicle dynamics model with weight transfer and tire load sensitivity enabled.

| Preset | 0–100 km/h | 0–160 km/h | Max Speed | Skidpad | Max Corner Speed | 100–0 km/h | 160–0 km/h |
|---|---:|---:|---:|---:|---:|---:|---:|
| Balanced | 4.06 s | 6.98 s | 238.7 km/h | 1.12 g | 79.9 km/h | 37.0 m | 91.9 m |
| Acceleration | **3.28 s** | Not Reached | 147.9 km/h | 1.30 g | 86.4 km/h | 32.7 m | 81.2 m |
| Grip | 3.40 s | **6.72 s** | 193.5 km/h | **1.71 g** | **98.8 km/h** | **29.9 m** | **73.8 m** |
| Velocity | 4.34 s | 8.94 s | **283.3 km/h** | 0.86 g | 70.2 km/h | 43.9 m | 109.1 m |

The results demonstrate the intended engineering tradeoffs.

### Acceleration

The Acceleration preset achieved the fastest 0–100 km/h result:

**3.28 seconds**

Its aggressive drivetrain configuration improves acceleration while significantly limiting maximum speed.

### Grip

The Grip preset achieved the strongest cornering and braking results:

- **1.71 g** maximum lateral acceleration
- **98.8 km/h** maximum skidpad cornering speed
- **29.9 m** 100–0 km/h braking distance
- **73.8 m** 160–0 km/h braking distance

### Velocity

The Velocity preset achieved the highest controlled maximum speed:

**283.3 km/h**

It sacrifices acceleration, braking, and cornering capability for greater high-speed performance.

### Balanced

The Balanced preset remains competitive across all categories without being optimized for a single performance target.

---

# AI Benchmark Validation

Controlled tests evaluate individual areas of vehicle performance.

AeroRacer also includes an AI Benchmark Mode designed to evaluate complete vehicle performance around a race circuit.

To reduce driver variability, each configuration is tested using:

- The same AI driver
- The same Medium AI difficulty
- The same waypoint racing line
- The same track
- The same race conditions

Only the vehicle setup changes.

## Final AI Benchmark Results

| Preset | Best Lap | Total Time | Maximum Track Speed | Average Speed |
|---|---:|---:|---:|---:|
| Balanced | 13.95 s | 31.54 s | 163.6 km/h | 100.4 km/h |
| Acceleration | **13.61 s** | **30.37 s** | 174.7 km/h | **104.8 km/h** |
| Grip | 13.81 s | 30.61 s | 156.0 km/h | 102.6 km/h |
| Velocity | 13.64 s | 31.37 s | 174.4 km/h | 102.9 km/h |

The benchmark demonstrates that different engineering strategies can produce competitive lap performance for different reasons.

The Acceleration setup gains performance through stronger launches and corner exits.

The Velocity setup remains competitive through higher sustained speed.

The Grip setup compensates for lower straight-line performance with greater cornering capability.

The Balanced setup remains close to the specialized configurations while maintaining a general-purpose design.

This was one of the primary goals of AeroRacer: different vehicle configurations should represent meaningful engineering tradeoffs rather than simple upgrades where one setup is universally superior.

---

# Race Telemetry

Race sessions collect engineering telemetry that can later be analyzed in the Engineering Test Lab.

Recorded information includes:

- Vehicle speed
- Average speed
- Maximum speed
- Grip usage
- Slip angle
- Acceleration
- Braking
- Throttle input
- Brake input
- Aerodynamic drag
- Downforce

Telemetry is stored alongside the vehicle configuration used during the race.

This makes it possible to compare changes in vehicle setup against changes in simulated performance.

---

# Sector Analysis

AeroRacer divides race performance into track sectors.

Sector telemetry can include:

- Sector time
- Average speed
- Grip usage
- Slip angle
- Throttle usage
- Brake usage
- Aerodynamic behavior

The Engineering Test Lab can compare sector performance between runs.

This allows overall lap time differences to be broken down into more useful engineering observations.

For example, one configuration may gain time on high-speed sections while another gains time through technical corners.

---

# Correlation Analysis

The Engineering Test Lab includes scatter plots and regression analysis for exploring relationships between engineering inputs and performance outputs.

Examples include:

- Vehicle mass vs. lap time
- Tire width vs. grip
- Drag area vs. maximum speed
- Downforce vs. cornering performance
- Gear ratio vs. acceleration

This allows trends across multiple saved tests to be examined visually.

---

# Automated Parameter Sweeps

AeroRacer can automatically test ranges of selected engineering parameters.

Sweepable parameters include:

- Front wing angle
- Rear wing angle
- Gear ratio
- Tire width
- Ride height
- Body mass
- Engine power

The Test Lab evaluates the tested configurations and identifies the strongest result within the selected range.

This allows setup exploration to be performed automatically rather than requiring every configuration to be entered manually.

---

# Engineering Diagnosis and Setup Recommendations

Race telemetry and test results can be analyzed to produce engineering setup recommendations.

The recommendation system can identify areas of potential improvement and suggest vehicle configuration changes.

Recommended changes can then be applied and retested.

The resulting workflow is:

```text
Run Test
    ↓
Collect Data
    ↓
Analyze Performance
    ↓
Generate Recommendation
    ↓
Apply Setup
    ↓
Retest
```

---

# Software Architecture

AeroRacer separates vehicle configuration, shared physics calculations, simulation behavior, and engineering analysis.

## CarDesign

`CarDesign` represents the complete active vehicle configuration.

It combines data from systems including:

- Engine
- Gearbox
- Tires
- Suspension
- Body
- Aerodynamics

It also provides the canonical total vehicle mass used throughout the simulation.

## VehicleDynamics

`VehicleDynamics` contains shared physics calculations used throughout AeroRacer.

These calculations include:

- Aerodynamic drag
- Aerodynamic downforce
- Rolling resistance
- Longitudinal force calculations
- Traction limits
- Combined grip usage
- Weight transfer
- Tire load sensitivity
- Lateral acceleration limits

Using shared calculations helps keep the player vehicle, AI benchmark, and controlled Engineering Test Lab simulations consistent.

## Player Vehicle

The player vehicle consumes data from the active `CarDesign` and uses shared `VehicleDynamics` calculations to determine real-time behavior.

## AI Benchmark

The AI Benchmark uses a fixed AI driver and racing line while changing the active vehicle design.

This allows complete vehicle configurations to be compared with reduced driver variability.

## Engineering Test Lab

The Engineering Test Lab uses the same vehicle configuration data to run repeatable controlled simulations.

Results can then be stored for:

- Historical comparison
- Trend analysis
- Correlation analysis
- Engineering diagnosis
- CSV export

---

# Project Structure

```text
AeroRacer/
│
├── assets/
│   └── Visual and project assets
│
├── scenes/
│   └── Garage, race track, wind tunnel,
│       menus, and engineering scenes
│
├── scripts/
│   └── Vehicle physics, component systems,
│       AI, telemetry, UI, and engineering analysis
│
├── docs/
│   └── images/
│       ├── Engineering_lab.png
│       ├── Garage_scene.png
│       └── Wind_tunnel.png
│
├── project.godot
├── icon.svg
├── .gitignore
└── README.md
```

---

# Tech Stack

- Godot Engine 4.x
- GDScript
- Custom 2D vehicle dynamics
- 3D aerodynamic visualization
- Custom telemetry systems
- Automated engineering simulations
- Data visualization
- Regression and correlation analysis
- CSV data export

---

# Running AeroRacer

## Requirements

- Godot Engine 4.x

## Setup

1. Clone the repository.

```bash
git clone <repository-url>
```

2. Open Godot.

3. Import the project by selecting:

```text
project.godot
```

4. Open the project.

5. Run the main scene.

No external dependencies are currently required outside of Godot.

---

# Current Project Status

The major software and vehicle-physics systems have been implemented and validated through controlled testing and AI benchmark runs.

Core vehicle physics is currently considered feature-complete and is under a major-physics feature freeze.

Current software work is focused on:

- Bug fixes
- User-interface cleanup
- Repository and documentation polish

The next major stage of the project is physical vehicle validation.

---

# Future Work — Physical RC Vehicle Validation

The next stage of AeroRacer is to extend the project from simulation into physical experimentation using an instrumented RC vehicle.

The goal is to create a complete simulation-to-reality engineering workflow.

Planned development includes:

- Building a physical RC test platform
- Instrumenting the vehicle with sensors
- Recording real acceleration data
- Measuring braking performance
- Measuring cornering behavior
- Recording physical vehicle telemetry
- Recreating AeroRacer controlled tests with the RC vehicle
- Comparing simulation predictions against measured results
- Quantifying simulation error
- Calibrating simulation parameters using experimental data

The intended workflow is:

```text
Design Vehicle Setup
        ↓
Simulate Performance
        ↓
Generate Predictions
        ↓
Configure Physical Vehicle
        ↓
Run Real-World Tests
        ↓
Collect Sensor Data
        ↓
Compare Simulation vs. Reality
        ↓
Calibrate Model
```

This stage will allow AeroRacer to evolve from a standalone vehicle simulator into a complete engineering validation platform.

---

# Project Motivation

AeroRacer was developed as an independent mechanical engineering and software project exploring the intersection of:

- Vehicle dynamics
- Aerodynamics
- Mechanical engineering
- Simulation
- Data analysis
- Telemetry
- Software development
- Experimental validation

The primary goal of the project is to understand how engineering decisions affect vehicle performance and to build a platform capable of testing those decisions through simulation and eventually validating them against a physical vehicle.
