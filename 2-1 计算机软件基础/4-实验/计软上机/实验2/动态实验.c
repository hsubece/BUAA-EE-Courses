#include <stdio.h>
struct node{
	int w;
	int v;
} back[8]; 
int m[8][150]={0};
int main()
{
	int w[8]={0,35,30,60,50,40,10,25};
	int v[8]={0,10,40,30,50,35,40,30};
	int i,j;
	for(i=0;i<8;i++)
	{
		back[i].w=w[i];
		back[i].v=v[i];
	}	
	for(i=1;i<8;i++)
	{
		for(j=0;j<=150;j++)
		{
			if(j>=back[i].w)m[i][j]=(m[i-1][j-back[i].w]+back[i].v)>m[i-1][j]?(m[i-1][j-back[i].w]+back[i].v):m[i-1][j];
			else m[i][j]=m[i-1][j];
		}
	}
	printf("物品编号:\n");
	for(i=7,j=150;i>0&&j>0;i--)
	{
		if(m[i][j]==m[i-1][j-w[i]]+v[i])
		{
			printf("%d\n",i);
			j=j-w[i];
		}
	}
	printf("总价值：%d\n",m[7][150]);
	return 0;
} 
