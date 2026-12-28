#include<stdio.h>
#include<string.h>
#include<stdlib.h>
#include<ctype.h>

typedef struct STRING
{
	char s[20];
	int hamcode;
}Info;

Info str[20];
int n;

int compare(const void* _a,const void *_b)
{
	Info *a=(Info*)_a;
	Info *b=(Info*)_b;
	return strcmp(a->s,b->s);
}
void Merge_Sort(Info *x,int n);
void Merge_Adjust(Info *x,Info *tmp,int left,int right);
void merge(Info *x,Info *tmp,int left,int center,int right);

int main()
{
	scanf("%d",&n);
	for(int i=0;i<n;i++)
		scanf("%s",str[i].s);
	
	qsort(str+1,n-1,sizeof(Info),compare);
	
	int len=strlen(str[0].s);
	for(int i=1;i<n;i++)
	{
		int ans=0;
		for(int j=0;j<len;j++)
			if(str[0].s[j]!=str[i].s[j])
				ans++;
		str[i].hamcode=ans;
	}
	
	Merge_Sort(str+1,n-1);
	for(int i=1;i<n;i++)
		printf("%s %s %d\n",str[0].s,str[i].s,str[i].hamcode);
	return 0;
}

void merge(Info *x,Info *tmp,int left,int center,int right)
{
	int i=left,j=center+1,k=left;
	while(i<=center && j<=right)
	{
		if(x[i].hamcode>=x[j].hamcode)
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

void Merge_Adjust(Info *x,Info *tmp,int left,int right)
{
	if(left<right)
	{
		int center=(left+right)/2;
		Merge_Adjust(x,tmp,left,center);
		Merge_Adjust(x,tmp,center+1,right);
		merge(x,tmp,left,center,right);
	}
}

void Merge_Sort(Info *x,int n)
{
	Info *tmp;
	tmp=(Info*)malloc(sizeof(Info)*n);
	if(tmp!=NULL)
	{
		Merge_Adjust(x,tmp,0,n-1);
		free(tmp);
	}
}