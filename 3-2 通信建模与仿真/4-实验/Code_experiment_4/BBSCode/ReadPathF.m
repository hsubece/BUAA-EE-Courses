function [Sig] = ReadPathF(path)
filenamere = path(1,:);
filenameim = path(2,:);
fidre = fopen(filenamere,'r');          
if(fidre>0)    
    Sigre = fread(fidre,'float32');
else 
    Sigre = NULL;
end       
fidim = fopen(filenameim,'r');          
if(fidim>0)    
    Sigim = fread(fidim,'float32');
else 
    Sigim = NULL;
end  
Sig = complex(Sigre,Sigim);