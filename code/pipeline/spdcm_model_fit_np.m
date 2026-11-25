function [curr_DCM]=spdcm_model_fit_np(A,input_data,nodes_names,pars,numpoints)
%This is the function for the fitting of DCM models
% Input parameters:
% A  -- connectivity matrix which can be fully connected or
% manually designed in accordance with a priori assumptions
% input_data -- path to the bold signals
% nodes_names -- labels of the nodes in the model
% curr_index -- a current subject index (subid) 
% pars -- values of parameters (TR,TE) necessary for the fitting of the DCM model
%
% Output: the output matlab structure curr_DCM.mat comprising the resulting
% connectivity matrix (DCM.Ep.A) along with all other parameters of the fitted DCM model 
% as well as the bold signals used in computations.The computed connectivity matrix
% (curr_DCM.Ep.A) is saved in a separate csv-file.

     
    tmp= struct('xyz',[],'name','','Ic',[],'Sess',[],'def','','spec',[],...
                     'str','','XYZmm',[],'X0',[],'y',[],'u',[],'v',[],'s',[]);
    options= struct('nonlinear',0,'two_state',0,'stochastic',0,'centre',0,'endogenous',0);
    DCM= struct('a',[],'b',[],'c',[],'d',[],'U',[],'Y',[],'xY',tmp,'v',[],'n',[],'M',[],...
                     'TE',[],'delays',[],'options',options);
    clear('tmp','options');


 
    size_x=size(input_data);
    disp(['input matrix size is ' num2str(size_x(1)) 'x' num2str(size_x(2))]);
	clear xx;

        
    disp(nodes_names);    
   
    num_nodes=size_x(2);

    disp(['number of nodes is  ' num2str(num_nodes)]);
    disp(A);
    disp(['number of timepoints is  ' num2str(numpoints)]);
    
    
%    A=ones(num_nodes);

    B=zeros(num_nodes,num_nodes);
    C=zeros(num_nodes,1);
   
      for reg=1:size_x(2)
            DCM.Y.y(1:numpoints,reg)  = input_data(1:numpoints,reg);
            DCM.Y.name{reg} = nodes_names{reg};
        
            clear('Y','xY');
            DCM.delays(reg,1) = pars(1)/2;
      end

    DCM.n          = size_x(2);
    DCM.v          = numpoints;

    DCM.Y.dt       = pars(1);
   
    DCM.Y.Q        = spm_Ce(ones(1,DCM.n)*DCM.v);
    DCM.U.name     = {'null'};
    DCM.U.u        = zeros(DCM.n,1);

    DCM.TE         = pars(2);

    DCM.options.nonlinear  = 0;
    DCM.options.two_state  = 0;
    DCM.options.stochastic = 0;
    DCM.options.centre     = 0;
    DCM.options.endogenous = 0;
    DCM.options.nograph    = 1;
    DCM.options.maxnodes = 128;

    DCM.a          = A;
    DCM.b          = B;
    DCM.c          = C;
    DCM.d          = zeros(num_nodes,num_nodes,1);  % "0" for non-linear DCM

    [curr_DCM] = spm_dcm_fmri_csd(DCM);   



end
