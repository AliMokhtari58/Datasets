function [z, Sol1]=ParseSolutionCode(Sol,model)

 J=model.J; % number of Jobs
 P=model.P; % Process Time
 S=model.S; % Stages
 s=model.s; % Set-up Time
 q=Sol.q;   % jobs sequence
 m=model.m; % number of machines
 
 Pwork=model.Pwork;
 Pidle=model.Pidle;
 Psetup=model.Psetup;
Tmachine=sum(m);
Jvec=zeros(1,J);
Mvec=zeros(1,sum(m(1,:)));
ProcessTime=zeros(1,sum(m(1,:)));
jm=zeros(1,sum(m(1,:)));
STst=zeros(J*S,1);
PTst=zeros(J*S,1);
FTst=zeros(J*S,1);
STj=zeros(J*S,1);
PTj=zeros(J*S,1);
FTj=zeros(J*S,1);
Msel=zeros(J*S,1);
IdT=zeros(Tmachine,J*S);
IdS=zeros(Tmachine,J*S);
Jq=zeros(J*S,1);
SetupTime=zeros(S,1);
Spt=zeros(S,1);
ESWCons=zeros(1,J*S); % Cons of Consumed Energy & SDST

 for Stage=1:S
        Mstage=cumsum(m);
        if Stage==1 
         StageM=(1:Mstage(1,Stage));
         
            for j=1:J
              jq=q(j);
              Jq(j)=jq;
              indmtp=MachineWorkerSelection1(j,jq,jm,Stage,StageM,Jvec,Mvec,Sol,model);

              mtp=Mvec(indmtp); % Select Machine with minimum workload
               Msel(j,1)=indmtp;


               jmw=[Jvec(1,j),Mvec(indmtp)];
              sjm=max(jmw);
               if mtp==0           
                   Mvec(indmtp)=sjm+s(jq,jq,Stage)+P(jq,Stage); 
               FTj(j,1)= Mvec(indmtp);
               PTj(j,1)=P(jq,Stage);
               STj(j,1)=FTj(j,1)-PTj(j,1);
               FTst(j,1)=STj(j,1);
               PTst(j,1)=s(jq,jq,Stage);
               STst(j,1)=FTst(j,1)-PTst(j,1); 
                   
               else
                   pj=jm(1,indmtp);
                   Mvec(indmtp)=sjm+s(pj,jq,Stage)+P(jq,Stage);

               FTj(j,1)= Mvec(indmtp);
               PTj(j,1)=P(jq,Stage);
               STj(j,1)=FTj(j,1)-PTj(j,1);
               FTst(j,1)=STj(j,1);
               PTst(j,1)=s(pj,jq,Stage);
               STst(j,1)=FTst(j,1)-PTst(j,1); 
               
               end
               Jvec(1,j)=Mvec(indmtp);                              
               jm(1,indmtp)=jq;
               ProcessTime(1,indmtp)=ProcessTime(1,indmtp)+P(jq,Stage); % Save Process Time
               SetupTime(Stage,1)=SetupTime(Stage,1)+PTst(j,1); % Save SDST
               Spt(Stage,1)= Spt(Stage,1)+P(jq,Stage);
            end 
            
        else
           Stagemm=(Mstage(1,Stage-1)+1:Mstage(1,Stage));
            n1=J;
            n=n1*(Stage-1);
            [Jvec,indCvecf]=sort(Jvec);
            if Stage==2
              Jobs=q(indCvecf);
            else
              Jobs=Jobs(indCvecf);
            end
             for j=1:J
                 jq=Jobs(j);
            
               Jq(j+n,1)=jq;
               mc=cumsum(m);

               indmtp=MachineWorkerSelectionS(j,jq,jm,Stage,Stagemm,Jvec,Mvec,Sol,model);

               mtp=Mvec(indmtp);
               Msel(j+n,1)=indmtp;
               M=indmtp;

               jmw=[Jvec(1,j),Mvec(M)];
               if mtp==0 
                  Mvec(M)=Jvec(1,j)+P(jq,Stage);  

               FTj(j+n,1)= Mvec(M);
               PTj(j+n,1)=P(jq,Stage);
               STj(j+n,1)=FTj(j+n,1)-PTj(j+n,1);
               FTst(j+n,1)=STj(j+n,1);
               PTst(j+n,1)=s(jq,jq,Stage);
               STst(j+n,1)=FTst(j+n,1)-PTst(j+n,1);
               else
                   pj=jm(1,M);
                   stjj=[Mvec(M),Jvec(1,j)];

                   if Jvec(1,j)>= Mvec(M)
                           if (Jvec(1,j)-Mvec(M))<s(pj,jq,Stage)                         
                              Mvec(M)=Mvec(M)+s(pj,jq,Stage)+P(jq,Stage);                             
                           elseif (Jvec(1,j)-Mvec(M))>= s(pj,jq,Stage)
                            IdT(M,j+n)=Jvec(1,j)-s(pj,jq,Stage)- Mvec(M); 
                             Mvec(M)=Jvec(1,j)+P(jq,Stage);
                            end
                         
                   elseif   Mvec(M)> Jvec(1,j)
                       Mvec(M)=Mvec(M)+ s(pj,jq,Stage)+P(jq,Stage);

                   end  
               FTj(j+n,1)= Mvec(M);
               PTj(j+n,1)=P(jq,Stage);
               STj(j+n,1)=FTj(j+n,1)-PTj(j+n,1);
               FTst(j+n,1)=STj(j+n,1);
               PTst(j+n,1)=s(pj,jq,Stage);
               STst(j+n,1)=FTst(j+n,1)-PTst(j+n,1);
               end
               Jvec(1,j)=Mvec(M);               
               jm(1,M)=jq;
               ProcessTime(M)=ProcessTime(M)+P(jq,Stage); % Save Process Time
               SetupTime(Stage,1)=SetupTime(Stage,1)+ PTst(j+n,1); % Save SDST
         
               Spt(Stage,1)= Spt(Stage,1)+P(jq,Stage);  
             end 
        end      
 end
Cmax=max(Jvec); 
   
Tpt=Spt';
TEpt=Tpt.*Pwork';     % Total Processing Time

Tst=SetupTime';
TEst=Tst.*Psetup';    % Total SDST

   %% Calculate Process Time Cons 
   nM=sum(m);
   MachPrCons=zeros(1,nM);

   for i=1:nM
      mf=find(Msel==i);  % find machine 
      for m=1:numel(mf)
          if PTj(mf(m))>0
             MachPrCons(i)=MachPrCons(i)+Pwork(i);
          end         
      end
   end
   
  %% Calculate Sequence Dependent Set-up Time (SDST) Cons
   MachSTCons=zeros(1,nM);

   for i=1:nM
      mf=find(Msel==i);  % find machine 
      for m=1:numel(mf)
          if PTst(mf(m))>0
            MachSTCons(i)=MachSTCons(i)+Psetup(i);  
          end         
      end
   end
  
 %% Calculate Idle Time Cons under Time of Use
 
   MachIdleCons=zeros(1,nM);

   for i=1:nM
      mf=find(IdT(i,:)~=0);  % find Idle Time on Machine 
      if mf>0
          for m=1:numel(mf)
              if IdT(i,mf(m))>0
                 MachIdleCons(i)=MachIdleCons(i)+Pidle(i);
              end         
          end
      end
   end
   

%% Calculate Total Energy Consumption according to the policy
TECons=sum(MachPrCons)+sum(MachSTCons)+sum(MachIdleCons); % Total Energy Cons
%% Objectives Function   
 z=[Cmax
    TECons
     ];

%% OUtput
    Sol1.z=z;
    Sol1.TECons=TECons;
    Sol1.Cmax=Cmax;
    Sol1.Jq=Jq;
    Sol1.Msel=Msel;
    Sol1.STj=STj;
    Sol1.FTj=FTj;
    Sol1.STst=STst;
    Sol1.FTst=FTst;   
end
