# Andino Mobile Robot Simulation and ROS 2 Integration

**Author:** Kapil Meena  
**Platform:** Ubuntu 24.04 ARM64 (UTM on Apple Silicon)  
**Middleware:** ROS 2 Jazzy  
**Simulator:** Gazebo Harmonic  
**Robot:** Andino differential-drive mobile robot

## Overview
This project integrates the Andino mobile robot with Gazebo Harmonic and ROS 2 Jazzy. It covers simulation launch, ROS–Gazebo topic bridging, robot-state and sensor visualization in RViz2, and teleoperation.

## Work completed
- Launched Andino in a warehouse simulation world.
- Integrated Gazebo Harmonic with ROS 2 using `ros_gz_bridge`.
- Configured ROS 2 velocity commands to reach Gazebo.
- Bridged odometry, TF, joint states, camera information, camera images, and LiDAR data to ROS 2.
- Visualized the robot, TF frames, LiDAR points, and camera feed in RViz2.
- Inspected ROS 2 and Gazebo Transport topics.
- Verified stationary odometry against the Gazebo model pose.
- Operated the robot using Gazebo's built-in Teleop panel.

## Architecture
```text
ROS 2 Jazzy topics <-> ros_gz_bridge <-> Gazebo Harmonic
       |                                      |
       +---------------- RViz2 <--------------+
```

## Workspace
The active workspace used during development was `~/robotics_learning/andino_ws`:
```text
andino_ws/src/
├── andino_description/
├── andino_slam/
└── andino_gz/
    ├── config/bridge_config.yaml
    ├── launch/andino_gz.launch.py
    ├── launch/include/gz_ros_bridge.launch.py
    └── rviz/
        ├── andino_gz.rviz
        └── andino_gz_nav2.rviz
```

## Environment
- Ubuntu 24.04 ARM64
- ROS 2 Jazzy
- Gazebo Harmonic / Gazebo Sim 8
- `ros_gz_bridge`, `ros_gz_sim`, `rviz2`, `xacro`
- Andino description, SLAM, and Gazebo packages in the workspace

## Build and launch
```bash
cd ~/robotics_learning/andino_ws
source /opt/ros/jazzy/setup.bash
colcon build --symlink-install
source install/setup.bash
ros2 launch andino_gz andino_gz.launch.py nav2:=False rviz:=False
```

Launch RViz separately in another Ubuntu terminal:
```bash
source /opt/ros/jazzy/setup.bash
source ~/robotics_learning/andino_ws/install/setup.bash
ros2 run rviz2 rviz2 -d ~/robotics_learning/andino_ws/src/andino_gz/rviz/andino_gz.rviz
```

## ROS 2 and Gazebo interfaces
| ROS 2 topic | Message type | Direction |
|---|---|---|
| `/cmd_vel` | `geometry_msgs/msg/Twist` | ROS 2 to Gazebo |
| `/odom` | `nav_msgs/msg/Odometry` | Gazebo to ROS 2 |
| `/tf` | `tf2_msgs/msg/TFMessage` | Gazebo to ROS 2 |
| `/joint_states` | `sensor_msgs/msg/JointState` | Gazebo to ROS 2 |
| `/camera_info` | `sensor_msgs/msg/CameraInfo` | Gazebo to ROS 2 |
| `/image_raw` | `sensor_msgs/msg/Image` | Gazebo to ROS 2 |
| `/scan` | `sensor_msgs/msg/LaserScan` | Gazebo to ROS 2 |
| `/scan/points` | `sensor_msgs/msg/PointCloud2` | Gazebo to ROS 2 |

The exact bridge mapping is included in `config/bridge_config.yaml`.

## Useful verification commands
```bash
ros2 topic list
ros2 topic info -v /cmd_vel
ros2 topic echo /odom --once
gz topic -l
gz topic -i -t /model/andino/cmd_vel
gz topic -e -t /model/andino/pose
```

## Velocity control
Gazebo Teleop was verified using the topic `/model/andino/cmd_vel`.

ROS 2 velocity publishing uses `/cmd_vel` through the bridge. Example short, low-speed test:
```bash
ros2 topic pub -r 5 /cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.05}, angular: {z: 0.0}}"
```
Stop the publisher with `Ctrl+C`, then send zero velocity:
```bash
ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.0}, angular: {z: 0.0}}"
```
Keep Gazebo visible and be ready to pause the simulation during movement tests.

## Validation status
Confirmed during development:
- Gazebo simulation ran and simulation time advanced.
- Andino model appeared in the warehouse world.
- ROS 2 sensor and state topics were present.
- `/odom` produced valid odometry with frame `odom` and child frame `base_link`.
- Stationary odometry was approximately x=0.000517 m, y≈0 m, with near-zero velocity.
- Gazebo model pose matched the initial odometry position.
- RViz displayed the robot, TF, LiDAR points, and camera image.
- Gazebo Teleop buttons successfully moved the robot.
- ROS 2 `/cmd_vel` messages were published and a zero-velocity command was sent. End-to-end ROS 2 command-to-motion still needs a clearly observed confirmation.

## Next engineering task
Finish validating the ROS 2 `/cmd_vel` → `ros_gz_bridge` → Gazebo drive path. Compare the Gazebo model pose (`/model/andino/pose`) and ROS 2 odometry (`/odom`) before and after a short controlled test. Publishing a message alone is not proof of physical movement.

## Source snapshot note
This ZIP contains project documentation, the bridge configuration, and a read-only diagnostic helper. It is a structured project handoff, not a byte-for-byte export of the live Ubuntu workspace. The actual ROS package source folders and locally modified launch file remain in the Ubuntu VM and should be copied into this project folder before presenting it as a complete source-code repository.
