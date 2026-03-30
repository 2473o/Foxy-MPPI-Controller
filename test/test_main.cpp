#include <cstdio>
#include <cstdlib>

#include "gtest/gtest.h"
#include "rclcpp/rclcpp.hpp"

int main(int argc, char ** argv)
{
  ::testing::InitGoogleTest(&argc, argv);
  const int result = RUN_ALL_TESTS();
  if (rclcpp::ok()) {
    rclcpp::shutdown();
  }
  std::fflush(stdout);
  std::fflush(stderr);
  std::_Exit(result);
}
