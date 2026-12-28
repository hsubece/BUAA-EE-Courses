#include<stdio.h>
#include<stdlib.h>
#include<string.h>

typedef struct INFO
{
	int id;//学号
	char name[16];//姓名
	int locate;//登陆地点
	char time[7];//登陆时间
}Info;

int n;

int compare(const void *_a,const void *_b)
{
	Info *a=(Info*)_a;
	Info *b=(Info*)_b;
	return (a->id>b->id)?1:-1;
}

int main()
{
	scanf("%d",&n);
	Info stu[n+1];
	for(int i=0;i<n;i++)
	{
		scanf("%d ",&stu[i].id);
		scanf("%s ",stu[i].name);
		scanf("%d ",&stu[i].locate);
		scanf("%s",stu[i].time);
	}
	
	qsort(stu,n,sizeof(Info),compare);
	
	int tmpid[n],tmpindex=0;
	char tmpname[n][16];
	for(int i=0;i<n-1;i++)
	{
		if(stu[i].id==stu[i+1].id && stu[i].locate!=stu[i+1].locate)
		{
			int flag=0;
			for(int j=0;j<tmpindex;j++)
				if(stu[i].id==tmpid[j])
					flag=1;
			if(flag==0)
			{
				tmpid[tmpindex]=stu[i].id;
				strcpy(tmpname[tmpindex++],stu[i].name);
			}
		}
	}
	
	for(int i=0;i<tmpindex;i++)
	{
		printf("%d ",tmpid[i]);
		printf("%s\n",tmpname[i]);
	}
	return 0;
}