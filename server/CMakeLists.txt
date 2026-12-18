cmake_minimum_required(VERSION 3.20)
project(tempo_server VERSION 0.0.3 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE Debug CACHE STRING "Build type" FORCE)
endif()

option(TEMPO_BUILD_TESTS "Build unit tests" ON)
# OFF (default): download and build Drogon from source. Works the same on every
# platform. ON: use an installed Drogon package (apt, vcpkg, ...). Note: the
# Ubuntu libdrogon-dev package additionally needs libpq-dev libmariadb-dev
# libbrotli-dev libhiredis-dev libyaml-cpp-dev to be usable from CMake.
option(TEMPO_USE_SYSTEM_DROGON "Use an installed Drogon package" OFF)

# Windows (MSVC): protobuf, SQLite and Drogon's dependencies (jsoncpp, zlib, openssl)
# come from vcpkg, e.g. -DCMAKE_TOOLCHAIN_FILE=<vcpkg>/scripts/buildsystems/vcpkg.cmake
# -DVCPKG_TARGET_TRIPLET=x64-windows-static (no DLLs next to tempo_server.exe; also
# pass -DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreaded$<$<CONFIG:Debug>:Debug>).
# scripts/build.ps1 does all of this.

# --- Dependencies -----------------------------------------------------------

# SQLite first: Drogon's package config adds its own FindSQLite3 module to the
# module path, we want CMake's (SQLite::SQLite3 target).
find_package(SQLite3 REQUIRED)
find_package(Protobuf REQUIRED)

if(TEMPO_USE_SYSTEM_DROGON)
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

set(TEMPO_PROTO_DIR ${CMAKE_CURRENT_SOURCE_DIR}/../protocol/proto)
file(GLOB_RECURSE TEMPO_PROTO_FILES CONFIGURE_DEPENDS ${TEMPO_PROTO_DIR}/*.proto)
set(TEMPO_PROTO_OUT ${CMAKE_CURRENT_BINARY_DIR}/generated)
file(MAKE_DIRECTORY ${TEMPO_PROTO_OUT})

add_library(tempo_proto STATIC)
protobuf_generate(
  TARGET tempo_proto
  LANGUAGE cpp
  PROTOS ${TEMPO_PROTO_FILES}
  IMPORT_DIRS ${TEMPO_PROTO_DIR}
  PROTOC_OUT_DIR ${TEMPO_PROTO_OUT})
target_include_directories(tempo_proto PUBLIC ${TEMPO_PROTO_OUT})
target_link_libraries(tempo_proto PUBLIC protobuf::libprotobuf)

# --- Core library (everything except main, so tests can link it) -----------

add_library(tempo_core STATIC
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
  src/storage/store_results.cpp
  src/events/event_hub.cpp
  src/api/http_util.cpp
  src/api/routes.cpp
  src/api/routes_server.cpp
  src/api/routes_competitions.cpp
  src/api/routes_disciplines.cpp
  src/api/routes_clubs.cpp
  src/api/routes_participants.cpp
  src/api/routes_heats.cpp
  src/api/routes_results.cpp)
target_include_directories(tempo_core PUBLIC src)
target_link_libraries(tempo_core PUBLIC tempo_proto Drogon::Drogon SQLite::SQLite3)
target_compile_definitions(tempo_core PUBLIC TEMPO_SERVER_VERSION="${PROJECT_VERSION}")
if(MSVC)
  target_compile_options(tempo_core PRIVATE /W4)
  # Sources are UTF-8 (umlauts in texts); keep windows.h from defining min/max.
  target_compile_options(tempo_core PUBLIC /utf-8 /bigobj)
  target_compile_definitions(tempo_core PUBLIC NOMINMAX WIN32_LEAN_AND_MEAN _WIN32_WINNT=0x0A00)
else()
  target_compile_options(tempo_core PRIVATE -Wall -Wextra -Wpedantic)
endif()

add_executable(tempo_server src/main.cpp)
target_link_libraries(tempo_server PRIVATE tempo_core)
if(WIN32)
  # main.cpp uses CommandLineToArgvW (shell32).
  target_link_libraries(tempo_server PRIVATE shell32)
endif()

# --- Tests -------------------------------------------------------------------

if(TEMPO_BUILD_TESTS)
  enable_testing()
  add_executable(tempo_tests
    tests/test_main.cpp
    tests/rules_test.cpp
    tests/store_test.cpp
    tests/participants_test.cpp
    tests/event_hub_test.cpp
    tests/heats_test.cpp
    tests/results_test.cpp
    tests/write_rules_test.cpp
    tests/store_reads_test.cpp
    tests/http_util_test.cpp
    tests/proto_json_test.cpp
    tests/wal_test.cpp)
  target_link_libraries(tempo_tests PRIVATE tempo_core)
  add_test(NAME tempo_tests COMMAND tempo_tests)
endif()
