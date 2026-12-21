#include <iostream>
#include <glad/glad.h>
#include <glfw3.h>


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

	while (!glfwWindowShouldClose(window)) {

		glfwPollEvents();

		int width; int height;
		glfwGetFramebufferSize(window, &width, &height);
		glViewport(0,0,width, height);

		glClearColor(1.0f, 0.0f, 0.0f, 1.0f);
		glClear(GL_COLOR_BUFFER_BIT);

		glfwSwapBuffers(window);
	}

	glfwDestroyWindow(window);
	std::cout << "Terminated GLFW Window!\n";

	glfwTerminate();
	std::cout << "Terminated GLFW!\n";
	return 0;

}