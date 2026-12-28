#include<iostream>
#include<fstream>
#include<math.h>

using namespace std;
#define pi 3.1415926

ofstream fout("data.txt");
const int N=10;

const float domg=0.31415;
float dht[20];

double fx(int t)
{
	if(t==0)   return 1;
	else return 0;
}

double fy(int t)
{
	if(t<0) return 0;
	else
	{
		double r;
		r=1.3*fy(t-1)-0.4*fy(t-2)+fx(t-1);
		return r;
	}
}

void sim()
{
	int i,t;
	double ht,tomg,treal,timg,sreal,simg,ample,angle;
	t=0;
	while(t<=N)
	{
		ht=fy(t);
		dht[t]=ht;
		fout<<t<<" "<<ht<<endl;
		t++;
	}
	tomg=0;
	while(tomg<=2*pi)
	{
		sreal=0;  simg=0;
		for(i=0;i<=10;i++)
		{
			treal=dht[i]*cos(tomg);
			timg=dht[i]*sin(tomg);
			sreal+=treal;
			simg+=timg;
		}
		ample=sqrt(sreal*sreal+simg*simg);
		angle=atan(simg/sreal);
		fout<<tomg<<' '<<ample<<' '<<angle<<endl;
		tomg+=domg;
	}
}

int main()
{
	sim();
	system("pause");
	return 0;
}


