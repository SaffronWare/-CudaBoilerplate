#include <iostream>
#include <glad/glad.h>
#include <glfw3.h>

#include <imgui.h>
#include <backends/imgui_impl_opengl3.h>
#include <backends/imgui_impl_glfw.h>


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



	while (!glfwWindowShouldClose(window)) {

		glfwPollEvents();

		ImGui_ImplOpenGL3_NewFrame();
		ImGui_ImplGlfw_NewFrame();
		ImGui::NewFrame();

		ImGui::DockSpaceOverViewport();

		ImGui::Begin("Test Window");
		ImGui::Text("This is some useful text.");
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