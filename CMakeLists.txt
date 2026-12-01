cmake_minimum_required(VERSION 3.16)
project(StudentInformationSystem VERSION 0.1.0 LANGUAGES CXX)

option(SIS_WITH_LIBPQXX "Configure the libpqxx dependency for the Ubuntu build" ON)

add_executable(sis src/main.cpp src/cli.cpp)
target_include_directories(sis PRIVATE include)
target_compile_features(sis PRIVATE cxx_std_17)
set_target_properties(sis PROPERTIES CXX_EXTENSIONS OFF)

if(SIS_WITH_LIBPQXX)
    find_package(PkgConfig REQUIRED)
    pkg_check_modules(PQXX REQUIRED IMPORTED_TARGET libpqxx)
    target_link_libraries(sis PRIVATE PkgConfig::PQXX)
endif()
