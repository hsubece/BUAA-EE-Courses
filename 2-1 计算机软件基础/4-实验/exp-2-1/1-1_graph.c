#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <limits.h>
#define N 1000
#define p 0.05

int a[N][N] = {0};         // 边的连接关系
int number[N] = {0};   // 每个节点的度
double num[N] = {0};     // 每个节点的聚类系数
int type[N] = {0};  // 每种度的节点数量
double pp[N] = {0};   // 每种度的概率
double degree[N] = {0};  // 每种度的聚类系数
int sum_edge;               // 总边数
double total;              // 总聚类系数
int tdistance;
double q[N]={0}; 
int e[N][N]={0}; 

// 使用Dijkstra算法计算最短路径长度,折线小于直线的情况 
void dijkstra(int src, int distance[]) {
    int i,count,v;
    int visited[N] = {0};//初始都未被访问
    for (i = 0; i < N; i++) {//初始化为无穷大 
        distance[i] = INT_MAX;
    }

    distance[src] = 0;

    for (count = 0; count < N - 1; count++) {
        int min_distance = INT_MAX;
        int min_index;//定位 

        for (v = 0; v < N; v++) {
            if (!visited[v] && distance[v] < min_distance) {
                min_distance = distance[v];//visted=0执行if 
                min_index = v;
            }
        }//找到未被访问中离源最近的点

        visited[min_index] = 1;//标记已访问 
int v=0;
        for (v = 0; v < N; v++) {
            if (!visited[v] && a[min_index][v] && distance[min_index] + a[min_index][v] < distance[v]) {
                distance[v] = distance[min_index] + a[min_index][v];
            }
        }
    }
}

// 计算度度相关系数
double calculate_degree_correlation() {
    double sum_k = 0;
    double sum_k_sq = 0;
    double gj=0;
int i=0,j;
    for (i = 0; i < N; i++) {
        for (j = i + 1; j < N; j++) {
            if (a[i][j]==1) {
            	e[number[i]][number[j]]++;
            }
        }       
        if(type[i]!=0)
        	gj=gj+(double)i*pp[i]; //总的每种度的概率 *度 //q的分母   
    }
    int k=0;
    for(k=0;k<N;k++)
	{
		if(type[k]!=0)
		{
			q[k]=k*pp[k]/gj;//q的和一定为1 
			sum_k=sum_k+k*k*q[k]*q[k];
			sum_k_sq=sum_k_sq+k*q[k];			
		}			
	}	
	double fz=0;
	for(i=0;i<N;i++)
	{
		if(type[i]!=0)
		{
			for(j=0;j<N;j++)
			{
				if(type[j]!=0)
					fz=fz+i*j*((double)e[i][j]/(double)sum_edge-q[i]*q[j]);
			}
		}		
	}
	
    double r = fz/(double)(sum_k-(sum_k_sq)*(sum_k_sq));//double r = fz/(double)(gj - sum_k_sq*sum_k);
    
    return r;//返回相关系数
}

int main()
{
    FILE *fp1;
    int n,i,j,k;
    double r;
    srand(time(0));
    for(i=0;i<N;i++)
    {
        for(j=i+1;j<N;j++)
        {
             r = (double)rand() / (double)(RAND_MAX + 1);//其中 rand() 函数生成一个随机整数，RAND_MAX 是 rand() 函数可能生成的最大整数。将整数类型的随机数映射到0到1之间的浮点数范围。
            if (r < p) {
            	sum_edge++;
                a[i][j] = 1;
                a[j][i] = 1;
        }
    }
}//构建随机图

    for (i = 0; i < N; i++) {
        for (j = i + 1; j < N; j++) {
            if (a[i][j] == 1) {
                number[i]++;
                number[j]++;
            }
        }
        type[number[i]]++;
    }// 计算每个节点的度

fp1 = fopen("degreeDistribution.txt", "w");
    for (i = 0; i < N; i++) {
        if (type[i] != 0) {
            pp[i] = ((double)type[i]) / 1000.0;
            fprintf(fp1, "%d %lf\n", i, pp[i]);
        }
    }
    fclose(fp1);// 输出度

    
    printf("每个节点的聚类系数:\n");
    
    for (i = 0; i < N; i++) {
        n = 0;
        if (number[i] > 1) {
            for (j = 0; j < N; j++) {
                if (a[i][j] == 1) {
                    for (k = 0; k < N; k++) {
                        if (a[i][k] == 1 && a[j][k] == 1)
                            n++;
                    }
                }
            }
            num[i] = (double)n / (double)(number[i] * (number[i] - 1));//n已经相当于算了两遍连结节点数，故不用再乘以2 
            printf("节点 %d, 度 %d, 聚类系数 %f\n", i, number[i], num[i]);
            degree[number[i]] = degree[number[i]] + num[i];//每种度的聚类系数 
            total = total + num[i];
        }
    }// 每个节点的聚类系数和整个图的总聚类系数
    
	printf("整个图的总聚类系数: %lf\n", total / 1000.0);

    for (j = 0; j < 1000; j++) {
        int distance[N];
        dijkstra(j, distance);
        for (k = 0; k < 1000; k++) {
            if (j != k) {
                tdistance += distance[k];
            }
        }
    }
    printf("平均最短路径长度: %f\n", (double)(tdistance) / (double)(999 * 1000));// 使用Dijkstra算法计算平均最短路径长度

    // 计算度度相关系数
    double degree_correlation = calculate_degree_correlation();
    printf("度度相关系数: %10f\n", degree_correlation);

system("pause");
    return 0;

}