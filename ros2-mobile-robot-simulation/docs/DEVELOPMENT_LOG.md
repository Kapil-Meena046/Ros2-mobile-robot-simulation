# Development Log

## Environment
- Ubuntu 24.04 ARM64 in UTM on Apple Silicon.
- ROS 2 Jazzy and Gazebo Harmonic.
- Workspace: `~/robotics_learning/andino_ws`.
- Packages: `andino_description`, `andino_slam`, `andino_gz`.

## Integration and implementation
- Inspected the Andino Gazebo Jazzy branch for compatibility with ROS 2 Jazzy and Gazebo Harmonic.
- Assembled the local workspace and built the Andino packages.
- Adjusted the local Gazebo launch file to resolve Nav2 launch resources lazily when Nav2 is enabled. This allowed simulation launch with `nav2:=False` without installing the full Nav2 stack.
- Configured ROS–Gazebo bridges for velocity commands, odometry, TF, joint states, camera, and LiDAR.
- Launched Gazebo and RViz independently and verified the robot and sensor visualizations.

## Runtime observations
- ROS 2 `/cmd_vel` subscriber endpoint was `ros_gz_bridge`.
- Gazebo drive topic was `/model/andino/cmd_vel`, type `gz.msgs.Twist`.
- `/odom` reported frame `odom` and child frame `base_link`.
- Stationary position was approximately x=0.000517 m, y≈0 m, with near-zero velocity.
- Gazebo model pose matched the initial odometry.
- Gazebo Teleop panel successfully moved the robot.

## Pending
The ROS 2 velocity publisher emitted Twist messages, but robot movement was not clearly observed during that test. End-to-end ROS 2 command-to-motion validation remains pending. Compare Gazebo model pose and ROS 2 odometry before and after a short controlled test.
