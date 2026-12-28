#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <limits.h>
struct node{ 
	int v;//价值 
	int w;//质量  
};
struct node bag[8];
int m[8][150]={0};
int main()
{
    int i,j;
    int w[8]={0,35,30,60,50,40,10,25};
	int v[8]={0,10,40,30,50,35,40,30};
    for(i=0;i<8;i++)
    {
        bag[i].w=w[i];
        bag[i].v=v[i];
    }
    for(i=1;i<8;i++)
    {
        for(j=0;j<=150;j++)
        {
            if(j>=bag[i].w)
            {
                if((m[i-1][j-bag[i].w]+bag[i].v)>m[i-1][j])
                {
                    m[i][j]=(m[i-1][j-bag[i].w]+bag[i].v);
                }
                else{
                    m[i][j]=m[i-1][j];
                }
            }
            else{
                m[i][j]=m[i-1][j];
            }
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
    
    system("pause");
    return 0;
}