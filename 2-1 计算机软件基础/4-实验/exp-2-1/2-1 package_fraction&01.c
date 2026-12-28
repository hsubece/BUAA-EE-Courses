#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <limits.h>
struct node{
	int p;//序号 
	int v;//价值 
	int w;//质量 
	double r;//价值质量比 
};
struct node bag[7];
struct node temp;

void bubble_r()
{
	int i;
	for(i = 0;i < 6;i++)
	{
		int j;
		for(j = i + 1;j < 7;j++)
		{
			if(bag[j].r > bag[i].r)
			{
				temp = bag[j];
				bag[j] = bag[i];
				bag[i] = temp;
			}
		}
	}
} 

void bubble_v()
{
	int i;
	for(i = 0;i < 6;i++)
	{
		int j;
		for(j = i + 1;j < 7;j++)
		{
			if(bag[j].v > bag[i].v)
			{
				temp = bag[j];
				bag[j] = bag[i];
				bag[i] = temp;
			}
		}
	}
} 

int main()
{
	int p[7]={1,2,3,4,5,6,7};
	int w[7]={35,30,60,50,40,10,25};
	int v[7]={10,40,30,50,35,40,30};
	double r[7];
	double value1 = 0;
	int i, j, value2 = 0;
	int sumweight = 150;

	//分数背包
	printf("分数背包问题：\n"); 
	for(i = 0; i < 7;i++)
	{
		bag[i].p = p[i];
		bag[i].w = w[i];
		bag[i].v = v[i];
		bag[i].r= (double)v[i] / w[i];
	}	
	 
	bubble_r();
	
	for(i = 0; i < 7 && sumweight > 0; i++)
	{
		
			if(sumweight >= bag[i].w)
			{
				sumweight = sumweight - bag[i].w;
				value1 += bag[i].v;
				printf("物品：%d 重量：%d\n",bag[i].p,bag[i].w);
			}
			else
			{
				printf("物品：%d 重量：%d\n",bag[i].p,sumweight);
				value1 += sumweight * bag[i].r;
				break;
			}
		
	}
	printf("总价值：%f\n",value1);
	
	//0-1背包
	printf("0-1背包：\n");
	sumweight = 150;
	bubble_v();
	for(i = 0;i < 7; i++)
	{
		if(sumweight > 0)
		{
			if(sumweight >= bag[i].w)
			{
				sumweight = sumweight- bag[i].w;
				value2 += bag[i].v;
				printf("物品：%d\n",bag[i].p);
			}	
		}
	}
	printf("总价值：%d\n",value2);

    system("pause");
	return 0;
 } 
 


