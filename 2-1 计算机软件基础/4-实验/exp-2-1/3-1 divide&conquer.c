#include <stdlib.h>
#include <windows.h>
#include <time.h>
#include <stdio.h>

// 定义一个结构体来表示子数组的起始位置、终点位置和子数组和
struct SubarrayInfo
{
	int start;  // 子数组的起始位置
	int end;  // 子数组的终点位置
	int sum;  // 子数组的和
};

// 用二维数组存储中间结果，存储a[i]到a[j]之间子数组的和
int intermediateSums[1000][1000] = {0};

// 暴力遍历法求解最大子数组和
void bruteForceMaxSubarray(int arr[], int size)
{
	int i, j, k;
	int maxSum = 0;
	int start, end;
	for (i = 0; i < size; i++)
	{
		for (j = 1; j < size; j++)
		{
			for (k = i; k <= j; k++)
				intermediateSums[i][j] += arr[k];  // 计算子数组的和并存储在intermediateSums中
			if (intermediateSums[i][j] > maxSum)
			{
				maxSum = intermediateSums[i][j];
				start = i;
				end = j;
			}
		}
	}
    printf("暴力遍历：\n");
	printf("起始位置%d 终点位置%d 最大和%d\n", start, end, maxSum);  // 输出最大子数组和的起始位置、终点位置和和值
}

// 计算跨越中点的最大子数组
struct SubarrayInfo maxCrossingSubarray(int arr[], int low, int mid, int high)
{
	struct SubarrayInfo result;
	int leftSum = -500;
	int sum = 0;
	int i, j;
	// 从中点向左计算最大子数组和及其起始位置
	for (i = mid; i >= low; i--)
	{
		sum += arr[i];
		if (sum > leftSum)
		{
			leftSum = sum;
			result.start = i;
		}
	}

	int rightSum = -500;
	sum = 0;
	// 从中点向右计算最大子数组和及其终点位置
	for (j = mid + 1; j <= high; j++)
	{
		sum += arr[j];
		if (sum > rightSum)
		{
			rightSum = sum;
			result.end = j;
		}
	}
	result.sum = leftSum + rightSum;  // 计算跨越中点的最大子数组和
	return result;
}

// 使用分治法求解最大子数组和
struct SubarrayInfo divideAndConquerMaxSubarray(int arr[], int low, int high)
{
	struct SubarrayInfo result;
	if (high == low)
	{
		result.start = low;
		result.end = high;
		result.sum = arr[low];
		return result;
	}
	else
	{
		struct SubarrayInfo leftResult;
		struct SubarrayInfo rightResult;
		struct SubarrayInfo crossResult;
		int mid = (low + high) / 2;
		// 递归求解左右两侧的最大子数组和
		leftResult = divideAndConquerMaxSubarray(arr, low, mid);
		rightResult = divideAndConquerMaxSubarray(arr, mid + 1, high);
		crossResult = maxCrossingSubarray(arr, low, mid, high);
		// 返回最大的子数组和
		if (rightResult.sum > leftResult.sum && rightResult.sum > crossResult.sum)
			return rightResult;
		else if (leftResult.sum > rightResult.sum && leftResult.sum > crossResult.sum)
			return leftResult;
		else
			return crossResult;
	}
}

// 调用分治法求解最大子数组和，并输出结果
void findMaxSubarrayUsingDivideAndConquer(int arr[], int size)
{
	struct SubarrayInfo maxSubarray = divideAndConquerMaxSubarray(arr, 0, size - 1);
    printf("分治算法：\n");
	printf("起始位置%d 终点位置%d 最大和%d\n", maxSubarray.start, maxSubarray.end, maxSubarray.sum);
}

int main()
{
	// 初始化随机种子
	srand(time(0));
	
	// 定义一个16个元素的数组arr1
	int arr1[16] = {13, -3, -25, 20, -3, -16, -23, 18, 20, -7, 12, -5, -22, 15, -4, 7};
	
	// 定义两个随机数组RandArr1和RandArr2
	int RandArr1[100], RandArr2[1000];
    int i=0;
	for (i = 0; i < 100; i++)
		RandArr1[i] = rand() % 100 - 50;  // 生成范围在-50到49之间的随机数
	for (i = 0; i < 1000; i++)
		RandArr2[i] = rand() % 100 - 50;

	LARGE_INTEGER startTime, endTime, frequency;  // 用于计时
	QueryPerformanceFrequency(&frequency);  // 获取计时器的频率

	// 对arr1进行最大子数组和计算，并输出计算时间
	QueryPerformanceCounter(&startTime);
	bruteForceMaxSubarray(arr1, 16);
	QueryPerformanceCounter(&endTime);
	printf("遍历时间:%lf s\n", (double)(endTime.QuadPart - startTime.QuadPart) / (double)(frequency.QuadPart));

	QueryPerformanceCounter(&startTime);
	findMaxSubarrayUsingDivideAndConquer(arr1, 16);
	QueryPerformanceCounter(&endTime);
	printf("分治时间:%lf s\n", (double)(endTime.QuadPart - startTime.QuadPart) / (double)(frequency.QuadPart));

	// 对RandArr1进行最大子数组和计算，并输出计算时间
	QueryPerformanceCounter(&startTime);
	bruteForceMaxSubarray(RandArr1, 100);
	QueryPerformanceCounter(&endTime);
	printf("遍历时间:%lf s\n", (double)(endTime.QuadPart - startTime.QuadPart) / (double)(frequency.QuadPart));

	QueryPerformanceCounter(&startTime);
	findMaxSubarrayUsingDivideAndConquer(RandArr1, 100);
	QueryPerformanceCounter(&endTime);
	printf("分治时间:%lf s\n", (double)(endTime.QuadPart - startTime.QuadPart) / (double)(frequency.QuadPart));

	// 对RandArr2进行最大子数组和计算，并输出计算时间
	QueryPerformanceCounter(&startTime);
	bruteForceMaxSubarray(RandArr2, 1000);
	QueryPerformanceCounter(&endTime);
	printf("遍历时间:%lf s\n", (double)(endTime.QuadPart - startTime.QuadPart) / (double)(frequency.QuadPart));

	QueryPerformanceCounter(&startTime);
	findMaxSubarrayUsingDivideAndConquer(RandArr2, 1000);
	QueryPerformanceCounter(&endTime);
	printf("分治时间:%lf s\n", (double)(endTime.QuadPart - startTime.QuadPart) / (double)(frequency.QuadPart));
   system("pause");
	return 0;
}
