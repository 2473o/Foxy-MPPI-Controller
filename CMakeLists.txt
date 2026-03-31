cmake_minimum_required(VERSION 3.5)
project(mppic)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS ON)

add_definitions(-DXTENSOR_ENABLE_XSIMD)
add_definitions(-DXTENSOR_USE_XSIMD)

set(XTENSOR_USE_TBB 0)
set(XTENSOR_USE_OPENMP 0)


find_package(ament_cmake REQUIRED)
find_package(Boost REQUIRED)
find_package(xtensor REQUIRED)
include(CheckCXXCompilerFlag)
option(MPPIC_ENABLE_LTO "Enable -flto when supported by compiler/toolchain" OFF)

set(dependencies_pkgs
  rclcpp
  nav2_common
  pluginlib
  tf2
  geometry_msgs
  visualization_msgs
  nav_msgs
  nav2_core
  nav2_costmap_2d
  nav2_util
  tf2_geometry_msgs
  tf2_eigen
  tf2_ros
)

foreach(pkg IN LISTS dependencies_pkgs)
  find_package(${pkg} REQUIRED)
endforeach()

nav2_package()
set(mppic_compile_options
  -O3
  -finline-limit=1000000
  -ffp-contract=fast
  -ffast-math
)

string(TOLOWER "${CMAKE_SYSTEM_PROCESSOR}" mppic_system_processor)
if(mppic_system_processor MATCHES "^(x86_64|amd64|x86|i[3-6]86)$")
  check_cxx_compiler_flag(-mavx2 MPPIC_COMPILER_SUPPORTS_MAVX2)
  if(MPPIC_COMPILER_SUPPORTS_MAVX2)
    list(APPEND mppic_compile_options -mavx2)
  endif()

  check_cxx_compiler_flag(-mfma MPPIC_COMPILER_SUPPORTS_MFMA)
  if(MPPIC_COMPILER_SUPPORTS_MFMA)
    list(APPEND mppic_compile_options -mfma)
  endif()
endif()

if(mppic_system_processor MATCHES "^(aarch64|arm64)$")
  check_cxx_compiler_flag(-mcpu=native MPPIC_COMPILER_SUPPORTS_MCPU_NATIVE)
  if(MPPIC_COMPILER_SUPPORTS_MCPU_NATIVE)
    list(APPEND mppic_compile_options -mcpu=native)
  else()
    check_cxx_compiler_flag(-mtune=native MPPIC_COMPILER_SUPPORTS_MTUNE_NATIVE)
    if(MPPIC_COMPILER_SUPPORTS_MTUNE_NATIVE)
      list(APPEND mppic_compile_options -mtune=native)
    endif()
  endif()
endif()

if(MPPIC_ENABLE_LTO)
  check_cxx_compiler_flag(-flto MPPIC_COMPILER_SUPPORTS_FLTO)
  if(MPPIC_COMPILER_SUPPORTS_FLTO)
    list(APPEND mppic_compile_options -flto)
    if(COMMAND add_link_options)
      add_link_options(-flto)
    endif()
  endif()
endif()

add_compile_options(${mppic_compile_options})

add_library(mppic SHARED
  src/controller.cpp
  src/optimizer.cpp
  src/critic_manager.cpp
  src/trajectory_visualizer.cpp
  src/path_handler.cpp
  src/parameters_handler.cpp
  src/noise_generator.cpp
)

add_library(critics SHARED
  src/critics/obstacles_critic.cpp
  src/critics/goal_critic.cpp
  src/critics/goal_angle_critic.cpp
  src/critics/path_align_critic.cpp
  src/critics/path_follow_critic.cpp
  src/critics/path_angle_critic.cpp
  src/critics/prefer_forward_critic.cpp
  src/critics/twirling_critic.cpp
  src/critics/constraint_critic.cpp
)

set(libraries mppic critics)

foreach(lib IN LISTS libraries)
  target_compile_options(${lib} PUBLIC -fconcepts)
  target_include_directories(${lib} PUBLIC include ${xsimd_INCLUDE_DIRS} ${OpenMP_INCLUDE_DIRS})
  target_link_libraries(${lib} xtensor xtensor::optimize xtensor::use_xsimd)
  ament_target_dependencies(${lib} ${dependencies_pkgs})
endforeach()

install(TARGETS mppic critics
  ARCHIVE DESTINATION lib
  LIBRARY DESTINATION lib
  RUNTIME DESTINATION bin
)

install(DIRECTORY include/
  DESTINATION include/
)

if(BUILD_TESTING)
  find_package(ament_lint_auto REQUIRED)
  find_package(ament_cmake_gtest REQUIRED)
  set(AMENT_LINT_AUTO_EXCLUDE
    ament_cmake_cpplint
    ament_cmake_uncrustify
  )
  set(ament_cmake_copyright_FOUND TRUE)
  ament_lint_auto_find_test_dependencies()
  add_subdirectory(test)
  # add_subdirectory(benchmark)
endif()

ament_export_libraries(${libraries})
ament_export_dependencies(${dependencies_pkgs})
ament_export_dependencies(Boost)
ament_export_include_directories(include)
pluginlib_export_plugin_description_file(nav2_core mppic.xml)
pluginlib_export_plugin_description_file(mppic critics.xml)

ament_package()
