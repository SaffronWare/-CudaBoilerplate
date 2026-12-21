#include <iostream>
#include <glad/glad.h>
#include <glfw3.h>

#include <imgui.h>
#include <backends/imgui_impl_opengl3.h>
#include <backends/imgui_impl_glfw.h>

#include <cuda_runtime.h>
#include <cuda.h>
#include <cudaGL.h>
#include <cuda_gl_interop.h>
#include <surface_indirect_functions.h>
#include <vector_types.h>
#include <vector_functions.h>


#define CUDA_CHECK(par) while (true) \
{ \
cudaError_t err = (par); \
if (err != cudaSuccess) { \
	std::cerr << cudaGetErrorString(err) << std::endl; \
} \
else { break; }  }


__global__ void render(cudaSurfaceObject_t surf, int width, int height)
{
	int x = blockIdx.x * blockDim.x + threadIdx.x;
	int y = blockIdx.y * blockDim.y + threadIdx.y;

	if (x >= width || y >= height)
	{
		return;
	}

	float4 col = make_float4(1.0f, 0.0f, 0.0f, 1.0f);
	
	surf2Dwrite(col, surf, x * sizeof(float4), y);

	
}

void error_callback(int error, const char* description)
{
	fprintf(stderr, "Error: %s\n", description);
}

int main()
{
	glfwSetErrorCallback(error_callback);

	if (!glfwInit())
	{
		throw "GLFW Failed to Initialize\n";
	}

	std::cout << "GLFW Initialized!\n";

	glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 4);
	glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 6);
	glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE);

	GLFWwindow* window = glfwCreateWindow(1000, 1000, "Boilerplate Program", NULL, NULL);
	if (!window)
	{
		throw "Failed to initialize GLFW Window!\n";
	}
	std::cout << "GLFW Window Created\n";


	glfwMakeContextCurrent(window);

	gladLoadGLLoader((GLADloadproc)glfwGetProcAddress);
	gladLoadGL();

	IMGUI_CHECKVERSION();
	ImGui::CreateContext();
	ImGuiIO& io = ImGui::GetIO(); (void)io;
	io.ConfigFlags |= ImGuiConfigFlags_NavEnableKeyboard;
	ImGui::GetIO().ConfigFlags |= ImGuiConfigFlags_DockingEnable;
	

	ImGuiStyle& style = ImGui::GetStyle();
	ImGui::StyleColorsDark();
   
	style.FrameRounding = 3.0f;
	style.GrabRounding = 3.0f;

	// Setup scaling
	style.ScaleAllSizes(1.0f);
	style.FontScaleDpi = 1.0f;       

	ImGui_ImplGlfw_InitForOpenGL(window, true);
	ImGui_ImplOpenGL3_Init(nullptr);
	glfwSwapInterval(0);

	double startTime = glfwGetTime();
	double frameTime = 0.0;
	double fps;

	GLuint viewportTextureID;
	glGenTextures(1, &viewportTextureID);

	cudaGraphicsResource_t cudaBuffer;
	cudaArray_t arr;
	cudaResourceDesc desc{};
	cudaSurfaceObject_t surf;

	int oldviewwidth = -1;
	int oldviewheight = -1;

	while (!glfwWindowShouldClose(window)) {
		frameTime = glfwGetTime();
		fps = 1.0 / (frameTime - startTime);
		startTime = frameTime;
		glfwPollEvents();

		ImGui_ImplOpenGL3_NewFrame();
		ImGui_ImplGlfw_NewFrame();
		ImGui::NewFrame();

		ImGui::DockSpaceOverViewport();

		ImGui::Begin("Test Window");
		ImGui::Text("This is some useful text. %f", fps);
		ImGui::End();

		ImGui::Begin("Viewport");


		ImGui::BeginChild("child");

		auto wsize = ImGui::GetContentRegionAvail();
		int newviewwidth = static_cast<int>(wsize.x);
		int newviewheight = static_cast<int>(wsize.y);

		if (newviewwidth != oldviewwidth || newviewheight != oldviewheight)
		{
			std::cout << "Resizing Viewport!\n";

			
			glBindTexture(GL_TEXTURE_2D, viewportTextureID);

			glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA32F, newviewwidth, newviewheight, 0, GL_RGB, GL_FLOAT, nullptr);
			glBindTexture(GL_TEXTURE_2D, 0);

			if (oldviewwidth != -1)
			{
				CUDA_CHECK(cudaGraphicsUnregisterResource(cudaBuffer));
			}
			
			CUDA_CHECK(cudaGraphicsGLRegisterImage(&cudaBuffer, viewportTextureID, 
				GL_TEXTURE_2D, 
				cudaGraphicsRegisterFlagsSurfaceLoadStore));
			

			oldviewwidth = newviewwidth;
			oldviewheight = newviewheight;

		}

		glBindTexture(GL_TEXTURE_2D, viewportTextureID);

		CUDA_CHECK(cudaGraphicsMapResources(1, &cudaBuffer, 0));
		CUDA_CHECK(cudaGraphicsSubResourceGetMappedArray(&arr, cudaBuffer, 0, 0));


		desc.res.array.array = arr;
		desc.resType = cudaResourceTypeArray;


		CUDA_CHECK(cudaCreateSurfaceObject(&surf, &desc));

		static const unsigned int npp = 16;
		dim3 threads_per_block = dim3(npp, npp);
		dim3 blocks_per_grid = dim3((newviewwidth + npp - 1) / npp, (newviewheight + npp - 1) / npp);
		render <<<blocks_per_grid, threads_per_block>>> (surf, newviewwidth, newviewheight);

		CUDA_CHECK(cudaGraphicsUnmapResources(1, &cudaBuffer, 0));

		ImGui::Image(viewportTextureID, wsize, ImVec2(0, 1), ImVec2(1, 0));

		ImGui::EndChild();
		ImGui::End();
		ImGui::Render();


		int width; int height;
		glfwGetFramebufferSize(window, &width, &height);
		glViewport(0,0,width, height);

		glClearColor(1.0f, 0.0f, 0.0f, 1.0f);
		glClear(GL_COLOR_BUFFER_BIT);
		ImGui_ImplOpenGL3_RenderDrawData(ImGui::GetDrawData());

		glfwSwapBuffers(window);
		

	}

	ImGui_ImplOpenGL3_Shutdown();
	ImGui_ImplGlfw_Shutdown();
	ImGui::DestroyContext();

	glfwDestroyWindow(window);
	std::cout << "Terminated GLFW Window!\n";

	glfwTerminate();
	std::cout << "Terminated GLFW!\n";
	return 0;

}