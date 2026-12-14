cmake_minimum_required(VERSION 3.16)
project(StudentInformationSystem VERSION 1.0.0 LANGUAGES CXX)

option(SIS_WITH_LIBPQXX "Build the PostgreSQL-backed student commands" ON)

add_library(sis_validation STATIC src/validation.cpp)
target_include_directories(sis_validation PUBLIC include)
target_compile_features(sis_validation PUBLIC cxx_std_17)
set_target_properties(sis_validation PROPERTIES CXX_EXTENSIONS OFF)

add_executable(sis src/main.cpp src/cli.cpp)
target_link_libraries(sis PRIVATE sis_validation)
set_target_properties(sis PROPERTIES CXX_EXTENSIONS OFF)

if(SIS_WITH_LIBPQXX)
    find_package(PkgConfig REQUIRED)
    pkg_check_modules(PQXX REQUIRED IMPORTED_TARGET libpqxx)
    target_sources(sis PRIVATE src/student_store.cpp)
    target_compile_definitions(sis PRIVATE SIS_WITH_LIBPQXX)
    target_link_libraries(sis PRIVATE PkgConfig::PQXX)
endif()

include(CTest)
if(BUILD_TESTING)
    add_executable(validation-unit tests/unit.cpp)
    target_link_libraries(validation-unit PRIVATE sis_validation)
    set_target_properties(validation-unit PROPERTIES CXX_EXTENSIONS OFF)
    add_test(NAME validation-unit COMMAND validation-unit)
endif()
