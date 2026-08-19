cmake_minimum_required(VERSION 3.20)

project(Blackhole LANGUAGES CXX)

include(FetchContent)

# Some fetched third-party dependencies (e.g. glew-2.2.0) declare a
# cmake_minimum_required older than what modern CMake still supports.
# This tells CMake to evaluate those old policies as if they were at
# least version 3.5 instead of erroring out.
set(CMAKE_POLICY_VERSION_MINIMUM 3.5)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(glfw3 CONFIG QUIET)
if(NOT glfw3_FOUND)
  set(GLFW_BUILD_DOCS OFF CACHE BOOL "" FORCE)
  set(GLFW_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
  set(GLFW_BUILD_TESTS OFF CACHE BOOL "" FORCE)
  set(GLFW_INSTALL OFF CACHE BOOL "" FORCE)
  FetchContent_Declare(
    glfw
    GIT_REPOSITORY https://github.com/glfw/glfw.git
    GIT_TAG 3.4
  )
  FetchContent_MakeAvailable(glfw)
endif()

find_package(glm CONFIG QUIET)
if(NOT glm_FOUND)
  FetchContent_Declare(
    glm
    GIT_REPOSITORY https://github.com/g-truc/glm.git
    GIT_TAG 1.0.1
  )
  FetchContent_MakeAvailable(glm)
endif()

find_package(GLEW CONFIG QUIET)
if(NOT GLEW_FOUND)
  set(glew-cmake_BUILD_SHARED OFF CACHE BOOL "" FORCE)
  set(ONLY_LIBS ON CACHE BOOL "" FORCE)
  # The nigels-com/glew Git repository does not contain the generated
  # sources (GL/wglew.h, src/glew.c, etc.) - those are only shipped in the
  # release tarball, so fetch that instead of doing a Git checkout.
  FetchContent_Declare(
    glew
    URL https://github.com/nigels-com/glew/releases/download/glew-2.2.0/glew-2.2.0.tgz
    DOWNLOAD_EXTRACT_TIMESTAMP true
    SOURCE_SUBDIR build/cmake
  )
  FetchContent_MakeAvailable(glew)
endif()

FetchContent_Declare(
  imgui
  GIT_REPOSITORY https://github.com/ocornut/imgui.git
  GIT_TAG v1.86
)
FetchContent_MakeAvailable(imgui)

FetchContent_Declare(
  stb
  GIT_REPOSITORY https://github.com/nothings/stb.git
  GIT_TAG master
)
FetchContent_MakeAvailable(stb)

add_library(imgui_core STATIC
  "${imgui_SOURCE_DIR}/imgui.cpp"
  "${imgui_SOURCE_DIR}/imgui_draw.cpp"
  "${imgui_SOURCE_DIR}/imgui_tables.cpp"
  "${imgui_SOURCE_DIR}/imgui_widgets.cpp"
)
target_include_directories(imgui_core PUBLIC "${imgui_SOURCE_DIR}")

add_library(stb_headers INTERFACE)
target_include_directories(stb_headers INTERFACE "${stb_SOURCE_DIR}")

file(GLOB SRC_FILES
  "${PROJECT_SOURCE_DIR}/src/*.h"
  "${PROJECT_SOURCE_DIR}/src/*.cpp"
  "${PROJECT_SOURCE_DIR}/src/*.c"
  "${PROJECT_SOURCE_DIR}/src/*.cc")

add_executable(${PROJECT_NAME} ${SRC_FILES})

target_include_directories(${PROJECT_NAME} PRIVATE "${PROJECT_SOURCE_DIR}/src")

target_link_libraries(${PROJECT_NAME} PRIVATE imgui_core)
target_link_libraries(${PROJECT_NAME} PRIVATE glfw)

if(TARGET GLEW::GLEW)
  target_link_libraries(${PROJECT_NAME} PRIVATE GLEW::GLEW)
elseif(TARGET GLEW::glew_s)
  target_link_libraries(${PROJECT_NAME} PRIVATE GLEW::glew_s)
elseif(TARGET glew_s)
  # The fetched glew-2.2.0 CMakeLists.txt only exposes its include directory
  # via $<INSTALL_INTERFACE:...>, which is never set up since we consume it
  # through FetchContent rather than an install/export, so add it manually.
  target_link_libraries(${PROJECT_NAME} PRIVATE glew_s)
  target_include_directories(${PROJECT_NAME} PRIVATE "${glew_SOURCE_DIR}/include")
else()
  message(FATAL_ERROR "GLEW target was not found after dependency setup.")
endif()

if(TARGET glm::glm)
  target_link_libraries(${PROJECT_NAME} PRIVATE glm::glm)
else()
  target_link_libraries(${PROJECT_NAME} PRIVATE glm)
endif()

target_link_libraries(${PROJECT_NAME} PRIVATE stb_headers)

if(MSVC)
  target_compile_definitions(${PROJECT_NAME} PRIVATE _CRT_SECURE_NO_WARNINGS)
endif()

# Copy assets files after build.
add_custom_command(
  TARGET ${PROJECT_NAME}
  POST_BUILD
  COMMAND ${CMAKE_COMMAND} -E copy_directory "${PROJECT_SOURCE_DIR}/assets"
          "$<TARGET_FILE_DIR:${PROJECT_NAME}>/assets")

add_custom_command(
  TARGET ${PROJECT_NAME}
  POST_BUILD
  COMMAND ${CMAKE_COMMAND} -E copy_directory "${PROJECT_SOURCE_DIR}/shader"
          "$<TARGET_FILE_DIR:${PROJECT_NAME}>/shader")
