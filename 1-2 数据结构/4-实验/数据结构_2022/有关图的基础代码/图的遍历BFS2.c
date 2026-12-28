#include<stdio.h>
#include<stdlib.h>

#define VMax 10000

typedef struct edge
{
	int adjvex;
	int weight;
	struct edge *next;
}*ELinkptr,ELink;
typedef struct ver
{
	int vertex;
	ELinkptr link;
}*VLinkptr,VLink;

void Create_Graph(VLinkptr graph,int n);
ELinkptr Insert_Graph(ELinkptr head,int aver,int weight);
void BFS_Travel(VLinkptr graph,int n);
void BFS(VLinkptr graph,int i);

int n,visited[VMax+1];
VLink G[VMax+1];

int main()
{
	scanf("%d",&n);
	Create_Graph(G,n);
	
	BFS_Travel(G,n);
	return 0;
}

void BFS_Travel(VLinkptr graph,int n)
{
	for(int i=1;i<=n;i++)
		if(visited[i]==0)
			BFS(graph,i);
}

void BFS(VLinkptr graph,int i)
{
	int tmp[n+1],rear=-1,front=0;
	printf("%d ",graph[i].vertex);
	visited[i]=1;
	tmp[++rear]=i;
	
	ELinkptr p;
	while(rear>=front)
	{
		i=tmp[front++];
		p=graph[i].link;
		for(;p!=NULL;p=p->next)
		{
			if(visited[p->adjvex]==0)
			{
				printf("%d ",graph[p->adjvex].vertex);
				visited[p->adjvex]=1;
				tmp[++rear]=p->adjvex;
			}
		}
	}
}

void Create_Graph(VLinkptr graph,int n)
{
	int v1,v2;
	for(int i=1;i<=n;i++)
	{
		scanf("%d%d",&v1,&v2);
		G[v1].vertex=v1;
		while(v2!=-1)
		{
			G[v1].link=Insert_Graph(G[v1].link,v2,1);
			//G[v2].link=Insert_Graph(G[v2].link,v1,1);
			scanf("%d",&v2);
		}
	}
}

ELinkptr Insert_Graph(ELinkptr head,int aver,int weight)
{
	ELinkptr e,p=head;
	e=(ELinkptr)malloc(sizeof(ELink));
	e->adjvex=aver; e->weight=weight; e->next=NULL;
	
	if(head==NULL)
		return e;
	
	while(p->next!=NULL)
		p=p->next;
	p->next=e;
	return head;
}