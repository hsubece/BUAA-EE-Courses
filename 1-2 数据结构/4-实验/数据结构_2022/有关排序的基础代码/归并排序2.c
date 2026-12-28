#include<stdio.h>
#include<stdlib.h>

void Merge_Sort(int *x,int n);
void Merge_Adjust(int *x,int *tmp,int left,int right);
void merge(int *x,int *tmp,int left,int center,int right);

int main()
{
	int n,a[100];
	scanf("%d",&n);
	for(int i=0;i<n;i++)
		scanf("%d",&a[i]);
	
	Merge_Sort(a,n);
	
	for(int i=0;i<n;i++)
		printf("%d ",a[i]);
	
	return 0;
}

void merge(int *x,int *tmp,int left,int center,int right)
{
	int i=left,j=center+1,k=left;
	while(i<=center && j<=right)
	{
		if(x[i]<=x[j])
			tmp[k++]=x[i++];
		else 
			tmp[k++]=x[j++];
	}
	while(i<=center)
		tmp[k++]=x[i++];
	while(j<=right)
		tmp[k++]=x[j++];
	
	for(int i=left;i<=right;i++)
	{
		x[i]=tmp[i];
	}
}

void Merge_Adjust(int *x,int *tmp,int left,int right)
{
	if(left<right)
	{
		int center=(left+right)/2;
		Merge_Adjust(x,tmp,left,center);
		Merge_Adjust(x,tmp,center+1,right);
		merge(x,tmp,left,center,right);
	}
}

void Merge_Sort(int *x,int n)
{
	int *tmp;
	tmp=(int*)malloc(sizeof(int)*n);
	if(tmp!=NULL)
	{
		Merge_Adjust(x,tmp,0,n-1);
		free(tmp);
	}
}