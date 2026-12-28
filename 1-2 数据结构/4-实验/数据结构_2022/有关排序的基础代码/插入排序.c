#include<stdio.h>
#include<string.h>
/*
稳定性： 稳定 
时间复杂度：最佳情况：n-1次比较，0交换，O(n)  
			最差情况：比较和交换次数为O(n2)  
			平均情况：O(n2)
空间复杂度：O(1) 
			注：此处仅考虑辅助空间 实际上全量数据必须加载在内存
*/

void Insert_Sort1(int *x,int n);
void Insert_Sort2(int *x,int n);
void Insert_Sort3(int *x,int n);

int main()
{
	int n,a[100];
	scanf("%d",&n);
	for(int i=0;i<n;i++)
	{
		scanf("%d",&a[i]);
	}
	
	Insert_Sort3(a,n);
	for(int i=0;i<n;i++)
		printf("%d ",a[i]);
	return 0;
}
void Insert_Sort1(int *x,int n)
{
	for(int i=1;i<n;i++)
	{
		for(int j=0;j<i;j++)
		{
			if(x[j]<=x[i]) continue;
			else
			{
				int tmp=x[i];
				memmove(x+j+1,x+j,(i-j)*sizeof(int));
				x[j]=tmp;
			}
		}
	}
}

void Insert_Sort2(int *x,int n)
{
	int tmp,i,j;
	for(i=1;i<n;i++)
	{
		tmp=x[i];
		for(j=i-1;j>=0&&x[j]>tmp;j--)
		{
			x[j+1]=x[j];//是j+1！！！而不是i！！
		}
		x[j+1]=tmp;
	}
}

void Insert_Sort3(int *x,int n)
{
	int i,j;
	int front,mid,last;
	/*
	**我的算法如下
	**一个难办的问题是,查找完了之后不知道该插入左边还是右边
	**故通过再判断x[front]与x[i]的关系以得出结论
	for(int i=1;i<n;i++)
	{
		front=0; last=i-1; mid=(front+last)/2;
		while(front<last)
		{
			if(x[mid]>x[i]) 
				last=mid-1;
			else
				front=mid+1;
			mid=(front+last)/2;
		}
		if(x[front]<=x[i]) front++;
		
		int tmp=x[i];
		memmove(x+front+1,x+front,(i-front)*sizeof(int));
		x[front]=tmp;
	}
	*/
	
	/*
	**老师给的算法
	*/
	int tmp;
	for(i=1;i<n;i++)
	{
		tmp=x[i];
		front=0; last=i-1;
		while(front<=last)
		{
			mid=(front+last)/2;
			if(x[mid]>x[i])
				last=mid-1;
			else
				front=mid+1;
		}
		
		for(j=i-1;j>=front;j--)
			x[j+1]=x[j];
		x[front]=tmp;
	}
}