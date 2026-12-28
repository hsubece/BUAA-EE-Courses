#include<stdio.h>
#include<stdlib.h>
#include<windows.h>
#include<time.h>
struct node
{
	int left;
	int right;
	int sum;
};
int V[1000][1000]={0};
void bianli(int a[],int b)
{
	int i,j,k;
	int max=0;
	int m,n;
	for(i=0;i<b;i++)
	{
		for(j=1;j<b;j++)
		{
			for(k=i;k<=j;k++)
				V[i][j]+=a[k]; 
			if(V[i][j]>max)
			{
				max=V[i][j];
				m=i;
				n=j;
			}
		}
	}
	printf("起始位置%d 终点位置%d 最大和%d\n",m,n,max);
}
struct node Max_crossing(int a[],int low,int mid,int high)//跨越数组 
{
	struct node array1;
	int left_sum=-500;
	int sum=0;
	int i,j;
	for(i=mid;i>=low;i--)
	{
		sum+=a[i];
		if(sum>left_sum)
		{
			left_sum=sum;
			array1.left=i;
		}
	}
	
	int right_sum=-500;
	sum=0;
	for(j=mid+1;j<=high;j++)
	{
		sum+=a[j];
		if(sum>right_sum)
		{
			right_sum=sum;
			array1.right=j;
		}
	}
	array1.sum=left_sum+right_sum;
	return array1;
}
struct node Max_subarray(int a[],int low,int high)
{
	struct node array2;
	if(high==low)
	{
		array2.left=low;
		array2.right=high;
		array2.sum=a[low];
		return array2;
	}
	else
	{
		struct node left_array;
		struct node right_array;
		struct node cross_array;
		int mid=(low+high)/2;
		left_array=Max_subarray(a,low,mid);
		right_array=Max_subarray(a,mid+1,high);
		cross_array=Max_crossing(a,low,mid,high);
		if(right_array.sum>left_array.sum&&right_array.sum>cross_array.sum)
			return right_array;
		else if(left_array.sum>right_array.sum&&left_array.sum>cross_array.sum)
			return left_array;
		else
			return cross_array;
	}
}
void fenzhi(int a[],int n)
{
	struct node array_max=Max_subarray(a,0,n-1);
	printf("起始位置%d 终点位置%d 最大和%d\n",array_max.left,array_max.right,array_max.sum);
} 
int main()
{
	int i,j,k;
	int a1[16]={13,-3,-25,20,-3,-16,-23,18,20,-7,12,-5,-22,15,-4,7};
	srand(time(0));
	int Q1[100],Q2[1000];
	for(i=0;i<100;i++)
		Q1[i]=rand()%100-50;
	for(i=0;i<1000;i++)
		Q2[i]=rand()%100-50;
	LARGE_INTEGER t1,t2,f;
	QueryPerformanceFrequency(&f); 
	//原始数组 	
	QueryPerformanceCounter(&t1);
	bianli(a1,16);
	QueryPerformanceCounter(&t2);
	printf("遍历时间:%lf s\n",(double)(t2.QuadPart-t1.QuadPart)/(double)(f.QuadPart));
	QueryPerformanceCounter(&t1);
	fenzhi(a1,16);
	QueryPerformanceCounter(&t2);
	printf("分治时间:%lf s\n",(double)(t2.QuadPart-t1.QuadPart)/(double)(f.QuadPart));
	//100数组 
	QueryPerformanceCounter(&t1);
	bianli(Q1,100);
	QueryPerformanceCounter(&t2);
	printf("遍历时间:%lf s\n",(double)(t2.QuadPart-t1.QuadPart)/(double)(f.QuadPart));
	QueryPerformanceCounter(&t1);
	fenzhi(Q1,100);
	QueryPerformanceCounter(&t2);
	printf("分治时间:%lf s\n",(double)(t2.QuadPart-t1.QuadPart)/(double)(f.QuadPart));
	//1000数组 
	QueryPerformanceCounter(&t1);
	bianli(Q2,1000);
	QueryPerformanceCounter(&t2);
	printf("遍历时间:%lf s\n",(double)(t2.QuadPart-t1.QuadPart)/(double)(f.QuadPart));
	QueryPerformanceCounter(&t1);
	fenzhi(Q2,1000);
	QueryPerformanceCounter(&t2);
	printf("分治时间:%lf s\n",(double)(t2.QuadPart-t1.QuadPart)/(double)(f.QuadPart));
	return 0;
}

