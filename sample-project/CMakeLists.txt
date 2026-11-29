cmake_minimum_required(VERSION 3.16)
project(echse_sample LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_executable(echse_sample
    src/main.cpp
    src/compute.cpp
)
