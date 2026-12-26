#!/usr/bin/env bash
# Read-only ROS 2 / Gazebo diagnostics for the Andino simulation.
set -u
source /opt/ros/jazzy/setup.bash
if [[ -f "$HOME/robotics_learning/andino_ws/install/setup.bash" ]]; then
  source "$HOME/robotics_learning/andino_ws/install/setup.bash"
fi
echo "===== ROS 2 TOPICS ====="
ros2 topic list
echo
echo "===== ROS 2 CMD_VEL ENDPOINT ====="
ros2 topic info -v /cmd_vel
echo
echo "===== GAZEBO CMD_VEL TOPIC ====="
gz topic -i -t /model/andino/cmd_vel
echo
echo "===== GAZEBO TOPICS ====="
gz topic -l
