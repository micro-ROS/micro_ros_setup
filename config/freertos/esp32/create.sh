pushd $FW_TARGETDIR >/dev/null
    # Create a virtual environment
    python3 -m venv $FW_TARGETDIR/venv
    source $FW_TARGETDIR/venv/bin/activate

    # Install deps
    pip3 install catkin_pkg empy lark-parser colcon-common-extensions

    pip3 install virtualenv

    # Install toolchain
    mkdir toolchain

    pushd toolchain >/dev/null
        git clone -b v4.1 --recursive https://github.com/espressif/esp-idf.git

        mkdir espressif
        export IDF_TOOLS_PATH=$(pwd)/espressif
        export IDF_PATH=$(pwd)/esp-idf
        alias python=python3

        echo "Installing ESP-IDF tools"
        python3 esp-idf/tools/idf_tools.py install

        echo "Installing ESP-IDF virtualenv"
        dpkg -s python3-pip > /dev/null
        if [[ $? -ne 0 ]]; then
            echo "Error: python3-pip package must be installed before continuing..."
            exit 1
        fi
        python3 esp-idf/tools/idf_tools.py install-python-env

        eval $(python3 $FW_TARGETDIR/toolchain/esp-idf/tools/idf_tools.py export --prefer-system)

        # ESP-IDF v4.1 tooling imports pkg_resources, which setuptools dropped in release 81.
        # Its requirements.txt only pins setuptools>=21, so pin it back here.
        python3 -m pip install "setuptools<81" pyyaml

        . $IDF_PATH/export.sh

        pip3 install catkin_pkg lark-parser colcon-common-extensions

    popd >/dev/null

    # Import repos
    vcs import --input $PREFIX/config/$RTOS/$PLATFORM/board.repos >/dev/null

    # ignore broken packages
    touch mcu_ws/ros2/rcl_logging/rcl_logging_spdlog/COLCON_IGNORE
    touch mcu_ws/ros2/rcl_logging/rcl_logging_implementation/COLCON_IGNORE
    touch mcu_ws/ros2/rcl/COLCON_IGNORE
    touch mcu_ws/ros2/rosidl/rosidl_typesupport_introspection_cpp/COLCON_IGNORE
    touch mcu_ws/ros2/rcpputils/COLCON_IGNORE
    touch mcu_ws/ros2/ros2_tracing/test_tracetools/COLCON_IGNORE
    touch mcu_ws/uros/rcl/rcl_yaml_param_parser/COLCON_IGNORE
    touch mcu_ws/uros/rclc/rclc_examples/COLCON_IGNORE
    touch mcu_ws/ros2/ros2_tracing/lttngpy/COLCON_IGNORE
    touch mcu_ws/ros2/ros2_tracing/tracetools_launch_examples/COLCON_IGNORE
    # TEMPORARY: rosidl_buffer_py does not exist at the pinned ros2/rosidl commit
    # touch mcu_ws/ros2/rosidl/rosidl_buffer_py/COLCON_IGNORE
    # TEMPORARY: nothing requires these at the pinned ros2/rosidl commit, and they are
    # C++ with exceptions, so they cannot build here
    touch mcu_ws/ros2/rosidl/rosidl_buffer/COLCON_IGNORE
    touch mcu_ws/ros2/rosidl/rosidl_buffer_backend/COLCON_IGNORE
    touch mcu_ws/ros2/rosidl/rosidl_buffer_backend_registry/COLCON_IGNORE

popd >/dev/null
