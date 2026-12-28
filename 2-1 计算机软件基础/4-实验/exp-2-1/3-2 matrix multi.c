#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <windows.h>

// 定义全局变量和矩阵数组
int matrix_a[1010][1010], matrix_b[1010][1010], matrix_c[1010][1010];
int (*result_matrix)[1010];
int a11[1010][1010], a12[1010][1010], a21[1010][1010], a22[1010][1010];
int b11[1010][1010], b12[1010][1010], b21[1010][1010], b22[1010][1010];
int c11[1010][1010], c12[1010][1010], c21[1010][1010], c22[1010][1010];
int s1[1010][1010], s2[1010][1010], s3[1010][1010], s4[1010][1010], s5[1010][1010], s6[1010][1010], s7[1010][1010], s8[1010][1010], s9[1010][1010], s10[1010][1010];
int p1[1010][1010], p2[1010][1010], p3[1010][1010], p4[1010][1010], p5[1010][1010], p6[1010][1010], p7[1010][1010];

// Strassen算法函数
void strassen(int n, int a[1010][1010], int b[1010][1010], int (*result)[1010]) {
    if (n == 0) // 如果矩阵大小为0，则返回
        return;

    int i, j;
    int h = n / 2; // 将矩阵划分成四个子矩阵

    // 将输入的大矩阵按照规则拆分成小矩阵
    for (i = 1; i <= h; i++)
        for (j = 1; j <= h; j++) {
            a11[i][j] = a[i][j];
            a12[i][j] = a[i][j + n / 2];
            a21[i][j] = a[i + n / 2][j];
            a22[i][j] = a[i + n / 2][j + n / 2];
            b11[i][j] = b[i][j];
            b12[i][j] = b[i][j + n / 2];
            b21[i][j] = b[i + n / 2][j];
            b22[i][j] = b[i + n / 2][j + n / 2];
        }

 // 计算Strassen算法中涉及到的中间矩阵
    for (i = 1; i <= h; i++)
        for (j = 1; j <= h; j++) {
		s1[i][j]=b12[i][j]-b22[i][j];
		s2[i][j]=a11[i][j]+a12[i][j];
		s3[i][j]=a21[i][j]+a22[i][j];
		s4[i][j]=b21[i][j]-b11[i][j];
		s5[i][j]=a11[i][j]+a22[i][j];
		s6[i][j]=b11[i][j]+b22[i][j];
		s7[i][j]=a12[i][j]-a22[i][j];
		s8[i][j]=b12[i][j]+b22[i][j];
		s9[i][j]=a11[i][j]-a21[i][j];
		s10[i][j]=b11[i][j]+b12[i][j];
	} 
	strassen(h,a11,s1,p1);
	strassen(h,s2,b22,p2);
	strassen(h,s3,b11,p3);
	strassen(h,a22,s4,p4);
	strassen(h,s5,s6,p5);
	strassen(h,s7,s8,p6);
	strassen(h,s9,s10,p7);// 计算C矩阵的四个子矩阵
   // 类似地计算了c11、c12、c21、c22的值
	for(i=1;i<=h;i++)
	for(j=1;j<=h;j++)
	{
		c11[i][j]=p5[i][j]+p4[i][j]-p2[i][j]+p6[i][j];
		c12[i][j]=p1[i][j]+p2[i][j];
		c21[i][j]=p3[i][j]+p4[i][j];
		c22[i][j]=p1[i][j]+p5[i][j]-p3[i][j]-p7[i][j];
	}  
 
    
    // 将结果写入到结果矩阵中
	for(i=1;i<=h;i++)
	for(j=1;j<=h;j++)
	*(*(result+i)+j)=c11[i][j];
	for(i=1;i<=h;i++)
	for(j=1;j<=h;j++)
	*(*(result+i)+j)=c21[i][j];
	for(i=1;i<=h;i++)
	for(j=1;j<=h;j++)
	*(*(result+i)+j)=c12[i][j];
	for(i=1;i<=h;i++)
	for(j=1;j<=h;j++)
	*(*(result+i)+j)=c22[i][j];
}

int main() {
   int i, j, k, n;
    LARGE_INTEGER t1, t2, f; // 用于计时的变量
    result_matrix = matrix_c; // 将结果矩阵指针指向矩阵 C
    srand(time(0)); // 设置随机种子为当前时间

    // 初始化矩阵 A
    for (i = 1; i <= 1000; i++)
        for (j = 1; j <= 1000; j++)
            matrix_a[i][j] = (rand() % 101) - 50; // 生成范围在 -50 到 50 之间的随机数

    // 初始化矩阵 B
    for (i = 1; i <= 1000; i++)
        for (j = 1; j <= 1000; j++)
            matrix_b[i][j] = (rand() % 101) - 50; // 生成范围在 -50 到 50 之间的随机数

    QueryPerformanceFrequency(&f); // 获取计时器的频率

    n = 50; // 设置矩阵维数为50
    printf("维数50：\n");
    
    // 测试朴素算法的性能
    QueryPerformanceCounter(&t1); // 记录起始时间
    for (i = 1; i <= n; i++)
        for (j = 1; j <= n; j++) {
            *(*(result_matrix + i) + j) = 0;
            for (k = 1; k <= n; k++)
                *(*(result_matrix + i) + j) += matrix_a[i][k] * matrix_b[k][j];
        }
    QueryPerformanceCounter(&t2); // 记录结束时间
    printf("朴素算法:%f\n", (t2.QuadPart - t1.QuadPart) * 1.0 / f.QuadPart); // 输出朴素算法的运行时间

    // 测试 Strassen 算法的性能
    QueryPerformanceFrequency(&f); // 重新获取计时器的频率
    QueryPerformanceCounter(&t1); // 记录起始时间
    strassen(n, matrix_a, matrix_b, result_matrix); // 调用 Strassen 算法进行矩阵乘法
    QueryPerformanceCounter(&t2); // 记录结束时间
    printf("strassen算法:%f\n", (t2.QuadPart - t1.QuadPart) * 1.0 / f.QuadPart); // 输出 Strassen 算法的运行时间
    printf("\n");

   

    n = 100;
    printf("维数100：\n");
    QueryPerformanceCounter(&t1);
    for (i = 1; i <= n; i++)
        for (j = 1; j <= n; j++) {
            *(*(result_matrix + i) + j) = 0;
            for (k = 1; k <= n; k++)
                *(*(result_matrix + i) + j) += matrix_a[i][k] * matrix_b[k][j];
        }
    QueryPerformanceCounter(&t2);
    printf("朴素算法:%f\n", (t2.QuadPart - t1.QuadPart) * 1.0 / f.QuadPart);
    QueryPerformanceFrequency(&f);
    QueryPerformanceCounter(&t1);
    strassen(n, matrix_a, matrix_b, result_matrix);
    QueryPerformanceCounter(&t2);
    printf("strassen算法:%f\n", (t2.QuadPart - t1.QuadPart) * 1.0 / f.QuadPart);
    printf("\n");

    n = 200;
    printf("维数200：\n");
    QueryPerformanceCounter(&t1);
    for (i = 1; i <= n; i++)
        for (j = 1; j <= n; j++) {
            *(*(result_matrix + i) + j) = 0;
            for (k = 1; k <= n; k++)
                *(*(result_matrix + i) + j) += matrix_a[i][k] * matrix_b[k][j];
        }
    QueryPerformanceCounter(&t2);
    printf("朴素算法:%f\n", (t2.QuadPart - t1.QuadPart) * 1.0 / f.QuadPart);
    QueryPerformanceFrequency(&f);
    QueryPerformanceCounter(&t1);
    strassen(n, matrix_a, matrix_b, result_matrix);
    QueryPerformanceCounter(&t2);
    printf("strassen算法:%f\n", (t2.QuadPart - t1.QuadPart) * 1.0 / f.QuadPart);
    printf("\n");

     n = 500;
    printf("维数500：\n");
    QueryPerformanceCounter(&t1);
    for (i = 1; i <= n; i++)
        for (j = 1; j <= n; j++) {
            *(*(result_matrix + i) + j) = 0;
            for (k = 1; k <= n; k++)
                *(*(result_matrix + i) + j) += matrix_a[i][k] * matrix_b[k][j];
        }
    QueryPerformanceCounter(&t2);
    printf("朴素算法:%f\n", (t2.QuadPart - t1.QuadPart) * 1.0 / f.QuadPart);
    QueryPerformanceFrequency(&f);
    QueryPerformanceCounter(&t1);
    strassen(n, matrix_a, matrix_b, result_matrix);
    QueryPerformanceCounter(&t2);
    printf("strassen算法:%f\n", (t2.QuadPart - t1.QuadPart) * 1.0 / f.QuadPart);
    printf("\n");

n = 1000;
    printf("维数1000：\n");
    QueryPerformanceCounter(&t1);
    for (i = 1; i <= n; i++)
        for (j = 1; j <= n; j++) {
            *(*(result_matrix + i) + j) = 0;
            for (k = 1; k <= n; k++)
                *(*(result_matrix + i) + j) += matrix_a[i][k] * matrix_b[k][j];
        }
    QueryPerformanceCounter(&t2);
    printf("朴素算法:%f\n", (t2.QuadPart - t1.QuadPart) * 1.0 / f.QuadPart);
    QueryPerformanceFrequency(&f);
    QueryPerformanceCounter(&t1);
    strassen(n, matrix_a, matrix_b, result_matrix);
    QueryPerformanceCounter(&t2);
    printf("strassen算法:%f\n", (t2.QuadPart - t1.QuadPart) * 1.0 / f.QuadPart);
    printf("\n");
    system("pause");
    return 0;
}
