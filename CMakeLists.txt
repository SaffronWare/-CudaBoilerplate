
cmake_minimum_required (VERSION 3.18)

if (POLICY CMP0141)
  cmake_policy(SET CMP0141 NEW)
  set(CMAKE_MSVC_DEBUG_INFORMATION_FORMAT "$<IF:$<AND:$<C_COMPILER_ID:MSVC>,$<CXX_COMPILER_ID:MSVC>>,$<$<CONFIG:Debug,RelWithDebInfo>:EditAndContinue>,$<$<CONFIG:Debug,RelWithDebInfo>:ProgramDatabase>>")
endif()

project ("Cuda Boilerplate" LANGUAGES C CXX CUDA)

find_package(CUDAToolkit REQUIRED)


set(CMAKE_CUDA_ARCHITECTURES native)



add_executable (CMakeTarget  "Main.cpp" "dependencies//glad//src//glad.c"
"dependencies//imgui//backends//imgui_impl_opengl3.cpp" "dependencies//imgui//backends//imgui_impl_glfw.cpp"
"dependencies//imgui//imgui.cpp"
"dependencies//imgui//imgui_widgets.cpp"
"dependencies//imgui//imgui_tables.cpp"
"dependencies//imgui//imgui_draw.cpp"
"dependencies//imgui//imgui_demo.cpp"
"Render.cu"
)

target_include_directories(CMakeTarget PRIVATE "dependencies//glfw//include//GLFW")
add_subdirectory("dependencies//glfw")
target_link_libraries(CMakeTarget PRIVATE glfw)
target_include_directories(CMakeTarget PRIVATE "dependencies//glad//include//")
target_include_directories(CMakeTarget PRIVATE "dependencies//imgui//")
target_include_directories(CMakeTarget PRIVATE ${CMAKE_CUDA_TOOLKIT_INCLUDE_DIRECTORIES})
target_link_libraries(CMakeTarget PRIVATE CUDA::cudart)



if (CMAKE_VERSION VERSION_GREATER 3.12)
  set_property(TARGET CMakeTarget PROPERTY CXX_STANDARD 20)
endif()

