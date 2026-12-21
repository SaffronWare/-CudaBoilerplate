
cmake_minimum_required (VERSION 3.10)

if (POLICY CMP0141)
  cmake_policy(SET CMP0141 NEW)
  set(CMAKE_MSVC_DEBUG_INFORMATION_FORMAT "$<IF:$<AND:$<C_COMPILER_ID:MSVC>,$<CXX_COMPILER_ID:MSVC>>,$<$<CONFIG:Debug,RelWithDebInfo>:EditAndContinue>,$<$<CONFIG:Debug,RelWithDebInfo>:ProgramDatabase>>")
endif()

project ("Cuda Boilerplate")




add_executable (CMakeTarget  "Main.cpp" "dependencies//glad//src//glad.c")

target_include_directories(CMakeTarget PRIVATE "dependencies//glfw//include//GLFW")
add_subdirectory("dependencies//glfw")
target_link_libraries(CMakeTarget glfw)
target_include_directories(CMakeTarget PRIVATE "dependencies//glad//include//")



if (CMAKE_VERSION VERSION_GREATER 3.12)
  set_property(TARGET CMakeTarget PROPERTY CXX_STANDARD 20)
endif()

