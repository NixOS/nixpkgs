#include <volk.h>

int main(void)
{
	return volkInitialize() != VK_SUCCESS;
}
