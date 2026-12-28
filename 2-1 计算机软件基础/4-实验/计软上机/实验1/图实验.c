#include<stdio.h>
#include<math.h>
#include<stdlib.h>
#include<string.h>
#include<time.h>
#define N 1000
#define p 0.05
int a[N][N]={0};//边连线 
int e[N][N]={0}; //度度联合分布概率 
int degree_num[N]={0};//每个节点的度
double c_num[N]={0};//每个节点聚类系数 
int degree_kind[N]={0};//每个度的节点数 
double degree_kind_p[N]={0};//每个度的概率 
double c_degree[N]={0};//每个度的聚类系数 
int sidesum;//所有边数
double total;//全图聚类系数 
int distance_total;
int BFS(int i)
{ 	
	int distance[1000]={0};//距离
	int mark[1000]={0};//是否访问 
	int que[1000];//队列 
	int front=-1,rear=0,dis_sum=0,top,j; 
	que[rear]=i;
	mark[i]=1;
	while(front!=rear)
	{
		top=que[front];
		front++;
		for(j=0;j<1000;j++)
		{
			if(a[top][j]==1&&mark[j]!=1)
			{
				rear++;
				que[rear]=j;
				mark[j]=1;
				distance[j]=distance[top]+1;
			}
		}
	}
	for(j=0;j<1000;j++)
	{
		dis_sum+=distance[j];
	}
	return dis_sum;
} 
  
int main()
{
	int i,j,k,n;
	double er;
	//构造er随机图 
	srand(time(0));
	for(i=0;i<N;i++)
	{
		for(j=i+1;j<N;j++)
		{
			er=(double)rand()/(double)(RAND_MAX+1);
			if(er<p)
			{
				a[i][j]=1;
				a[j][i]=1;
				sidesum++; 
		    } 
		}
	}
	//计算每个节点的度
	for(i=0;i<N;i++)
	{
		for(j=i+1;j<N;j++)
		{
			if(a[i][j]==1)
			{ 
				degree_num[i]++;
				degree_num[j]++;
			} 			
		}
		degree_kind[degree_num[i]]++;	
	} 
	
	//输出度分布到文件
	FILE *fp1;
	fp1=fopen("degreeDistribution.txt","w");
	for(i=0;i<N;i++)
	{
		if(degree_kind[i]!=0)
		{
			degree_kind_p[i]=((double)degree_kind[i])/1000.0;
			fprintf(fp1,"%d %lf\n",i,degree_kind_p[i]);
		}
	}
	fclose(fp1);
	//计算每个节点聚类系数和全图聚类系数 
	printf("每个节点聚类系数：\n");
	for(i=0;i<1000;i++)
 	{
 		n=0;
 		if(degree_num[i]>1)
 		{
 			for(j=0;j<1000;j++)
 			{
 				if(a[i][j]==1)
 				{
 					for(k=0;k<1000;k++)
 					{
 						if(a[i][k]==1&&a[j][k]==1)
 							n++;
					}
				}
			}
			c_num[i]=(double)n/(double)(degree_num[i]*(degree_num[i]-1));
			printf("节点%d 度%d 聚类系数%f\n",i,degree_num[i],c_num[i]);
			c_degree[degree_num[i]]=c_degree[degree_num[i]]+c_num[i];
			total=total+c_num[i];
		}	
	}
	printf("整个图的聚类系数为：%lf\n",total/1000.0);
	//平均路径
	for(j=0;j<1000;j++)
        distance_total=distance_total+BFS(j);
	printf("平均路径长度为：%f\n",(double)(distance_total)/(double)(999*1000));
	//度度相关性
	for(i=0;i<N;i++)
	{
		for(j=i+1;j<N;j++)
		{
			if(a[i][j]==1)
				e[degree_num[i]][degree_num[j]]++;//有方向性是啥意思？？？eij=eji吗		
		}	
	}
	double jpj;
	for(j=0;j<1000;j++)
	{
	 	if(degree_kind[j]!=0)
	 		jpj=jpj+(double)j*degree_kind_p[j];
	}	
	double q[1000]={0};
	double fenmu,sumkqk,jkkqk;
	for(k=0;k<N;k++)
	{
		if(degree_kind[k]!=0)
		{
			q[k]=k*degree_kind_p[k]/jpj;
			jkkqk=jkkqk+k*k*q[k]*q[k];
			sumkqk=sumkqk+k*q[k];			
		}			
	}
	fenmu=jkkqk-sumkqk*sumkqk;
	double fenzi=0;
	for(j=0;j<N;j++)
	{
		if(degree_kind[j]!=0)
		{
			for(k=0;k<N;k++)
			{
				if(degree_kind[k]!=0)
					fenzi=fenzi+j*k*((double)e[j][k]/(double)sidesum-q[j]*q[k]);
			}
		}		
	}
	printf("度度相关系数：%lf",fenzi/fenmu);
	return 0;	
} 
