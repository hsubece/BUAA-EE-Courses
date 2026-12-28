#include<stdio.h>
#include<stdlib.h>
#include<string.h>
#include<math.h>
void hash1(int n,int m,int div,int *data)//线性探测，n关键字个数，m哈希表长度，data关键字序列 
{
	int h[20]={0};
	int key,i,j,k,successful=0,fail=0;
	for(i=0;i<n;i++)
	{
		key=data[i]%div;
		while(1)
		{
			successful++;
			if(h[key]==0)
			{
				h[key]=data[i];
				break;	
			}
			else
				key=(key+1)%m;
						
		}	
	}
	for(i=0;i<div;i++)
	{
    	key=i;
    	while(1)
		{
    		fail++;
    		if(h[key]==0)
				break;
    		else 
				key=(key+1)%m;
		}
	}
	for(i=0;i<m;i++)
		printf("%d ",h[i]);
	printf("\n");
	printf("查找成功的ASL：%lf\n",(double)successful/(double)n);
	printf("查找失败的ASL：%lf\n",(double)fail/(double)div);
}
void hash2(int n,int m,int div,int *data)//二次探测，n关键字个数，m哈希表长度，data关键字序列 
{
	int h[20]={0};
	int key,i,j=0,k,successful=0,fail=0,p;
		for(i=0;i<n;i++){
		key=data[i]%div;
		p=key;
		j=0;
		while(1){
			j++;
			successful++;
			if(h[key]==0){
				h[key]=data[i];
				break;
			}
			else {
                 if(j%2==1){
                 	key=(p+(j/2+1)*(j/2+1))%m;
				 }
				 else
				    key=(p-(j/2)*(j/2))%m; 
			}
		}	
	} 
	for(i=0;i<div;i++)
	{
		k=i;
	    j=0;
		while(1){
			fail++;
			j++;
			if(h[k]==0)break;
			else{
				if(j%2==1){
					k=(i+(j/2+1)*(j/2+1))%m;
				}
				else {
					k=((i-(j/2)*(j/2))%11+11)%m;
				}
			} 
		}
	}
	for(i=0;i<m;i++)
		printf("%d ",h[i]);
	printf("\n");
	printf("查找成功的ASL：%lf\n",(double)successful/(double)n);
	printf("查找失败的ASL：%lf\n",(double)fail/(double)div);
}
int main()
{
	int data1[12]={24,30,23,41,51,68,46,11,14,61,35};
	int data2[8]={46,25,40,15,67,34,6,21};
	printf("1.1:\n");
	hash1(11,15,13,data1);
	printf("1.2:\n");
	hash1(11,13,13,data1);
	printf("2.1:\n");
	hash1(8,11,11,data2);
	printf("2.2:\n");
	hash2(8,11,11,data2);
	return 0;
}

