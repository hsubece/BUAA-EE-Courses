#include <stdio.h>
struct node{
	int p;
	int v;
	int w;
	double r;
};
struct node back[7];
struct node stemp;
int main()
{
	int p[7]={1,2,3,4,5,6,7};
	int w[7]={35,30,60,50,40,10,25};
	int v[7]={10,40,30,50,35,40,30};
	double r[7];
	double value1=0;
	int i,j,value2=0;
	int sumweight=150;
	//分数背包
	printf("分数背包：\n"); 
	for(i=0;i<7;i++)
	{
		back[i].p=p[i];
		back[i].w=w[i];
		back[i].v=v[i];
		back[i].r=(double)v[i]/w[i];
	}	
	for(i=0;i<6;i++)
	{
		for(j=i+1;j<7;j++)
		{
			if(back[j].r>back[i].r)
			{
				stemp=back[j];
				back[j]=back[i];
				back[i]=stemp;
			}
		}
	}
	for(i=0;i<7;i++)
	{
		if(sumweight>0)
		{
			if(sumweight>back[i].w)
			{
				sumweight=sumweight-back[i].w;
				value1+=back[i].v;
				printf("序号：%d 重量：%d\n",back[i].p,back[i].w);
			}
			else
			{
				printf("序号：%d 重量：%d\n",back[i].p,sumweight);
				value1+=sumweight*back[i].r;
				break;
			}
		}
	}
	printf("总价值：%f\n",value1);
	
	//0-1背包

	printf("0-1背包：\n");
	sumweight=150;
	for(i=0;i<6;i++)
	{
		for(j=i+1;j<7;j++)
		{
			if(back[j].v>back[i].v)
			{
				stemp=back[j];
				back[j]=back[i];
				back[i]=stemp;
			}
		}
	}
	for(i=0;i<7;i++)
	{
		if(sumweight>0)
		{
			if(sumweight>back[i].w)
			{
				sumweight=sumweight-back[i].w;
				value2+=back[i].v;
				printf("序号：%d\n",back[i].p);
			}	
		}
	}
	printf("总价值：%d\n",value2);
	return 0;
 } 
