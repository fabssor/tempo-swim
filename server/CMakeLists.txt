cmake_minimum_required(VERSION 3.20)
project(swim_server VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE Debug CACHE STRING "Build type" FORCE)
endif()

option(SWIM_BUILD_TESTS "Build unit tests" ON)
# OFF (default): download and build Drogon from source. Works the same on every
# platform. ON: use an installed Drogon package (apt, vcpkg, ...). Note: the
# Ubuntu libdrogon-dev package additionally needs libpq-dev libmariadb-dev
# libbrotli-dev libhiredis-dev libyaml-cpp-dev to be usable from CMake.
option(SWIM_USE_SYSTEM_DROGON "Use an installed Drogon package" OFF)

# --- Dependencies -----------------------------------------------------------

# SQLite first: Drogon's package config adds its own FindSQLite3 module to the
# module path, we want CMake's (SQLite::SQLite3 target).
find_package(SQLite3 REQUIRED)
find_package(Protobuf REQUIRED)

if(SWIM_USE_SYSTEM_DROGON)
  find_package(Drogon CONFIG REQUIRED)
  message(STATUS "Using installed Drogon ${Drogon_VERSION}")
else()
  message(STATUS "Building Drogon from source")
  include(FetchContent)
  set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
  set(BUILD_CTL OFF CACHE BOOL "" FORCE)
  set(BUILD_ORM OFF CACHE BOOL "" FORCE)
  set(BUILD_BROTLI OFF CACHE BOOL "" FORCE)
  set(BUILD_YAML_CONFIG OFF CACHE BOOL "" FORCE)
  set(BUILD_TESTING OFF CACHE BOOL "" FORCE)
  FetchContent_Declare(drogon
    GIT_REPOSITORY https://github.com/drogonframework/drogon.git
    GIT_TAG v1.9.11
    GIT_SHALLOW TRUE)
  FetchContent_MakeAvailable(drogon)
  add_library(Drogon::Drogon ALIAS drogon)
endif()

# --- Protocol (generated from ../protocol/proto) ----------------------------

set(SWIM_PROTO_DIR ${CMAKE_CURRENT_SOURCE_DIR}/../protocol/proto)
file(GLOB_RECURSE SWIM_PROTO_FILES CONFIGURE_DEPENDS ${SWIM_PROTO_DIR}/*.proto)
set(SWIM_PROTO_OUT ${CMAKE_CURRENT_BINARY_DIR}/generated)
file(MAKE_DIRECTORY ${SWIM_PROTO_OUT})

add_library(swim_proto STATIC)
protobuf_generate(
  TARGET swim_proto
  LANGUAGE cpp
  PROTOS ${SWIM_PROTO_FILES}
  IMPORT_DIRS ${SWIM_PROTO_DIR}
  PROTOC_OUT_DIR ${SWIM_PROTO_OUT})
target_include_directories(swim_proto PUBLIC ${SWIM_PROTO_OUT})
target_link_libraries(swim_proto PUBLIC protobuf::libprotobuf)

# --- Core library (everything except main, so tests can link it) -----------

add_library(swim_core STATIC
  src/common/proto_json.cpp
  src/domain/rules.cpp
  src/domain/heats.cpp
  src/storage/database.cpp
  src/storage/migrations.cpp
  src/storage/store.cpp
  src/storage/store_competitions.cpp
  src/storage/store_disciplines.cpp
  src/storage/store_clubs.cpp
  src/storage/store_participants.cpp
  src/storage/store_heats.cpp
  src/events/event_hub.cpp
  src/api/http_util.cpp
  src/api/routes.cpp
  src/api/routes_server.cpp
  src/api/routes_competitions.cpp
  src/api/routes_disciplines.cpp
  src/api/routes_clubs.cpp
  src/api/routes_participants.cpp
  src/api/routes_heats.cpp)
target_include_directories(swim_core PUBLIC src)
target_link_libraries(swim_core PUBLIC swim_proto Drogon::Drogon SQLite::SQLite3)
target_compile_definitions(swim_core PUBLIC SWIM_SERVER_VERSION="${PROJECT_VERSION}")
if(MSVC)
  target_compile_options(swim_core PRIVATE /W4)
else()
  target_compile_options(swim_core PRIVATE -Wall -Wextra -Wpedantic)
endif()

add_executable(swim_server src/main.cpp)
target_link_libraries(swim_server PRIVATE swim_core)

# --- Tests -------------------------------------------------------------------

if(SWIM_BUILD_TESTS)
  enable_testing()
  add_executable(swim_tests
    tests/test_main.cpp
    tests/rules_test.cpp
    tests/store_test.cpp
    tests/participants_test.cpp
    tests/event_hub_test.cpp
    tests/heats_test.cpp)
  target_link_libraries(swim_tests PRIVATE swim_core)
  add_test(NAME swim_tests COMMAND swim_tests)
endif()
