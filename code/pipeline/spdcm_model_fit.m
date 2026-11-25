function [curr_DCM]=spdcm_model_fit(A,input_data,nodes_names,pars)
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

	num_signal_nodes = size(input_data, 2);
	num_label_nodes  = numel(nodes_names);

	if num_signal_nodes ~= num_label_nodes
    		error(['Input data contain %d regional time series, whereas ' ...
           	'nodes_names contains %d labels.'], ...
           	num_signal_nodes, num_label_nodes);
	end

	if ~isequal(size(A), [num_signal_nodes, num_signal_nodes])
    		error(['A-matrix size is %dx%d, but the input contains %d nodes.'], ...
           	size(A,1), size(A,2), num_signal_nodes);
	end
    	
	num_nodes = num_signal_nodes;
	disp(['input matrix size is ' num2str(size_x(1)) 'x' num2str(size_x(2))]);
	clear xx;

	% --- sanity checks ---
	if any(isnan(input_data(:)))
    		error('NaNs in BOLD signals');
	end

	if any(std(input_data)==0)
    		error('Constant ROI detected');
	end

	disp([min(input_data(:)) max(input_data(:)) std(input_data(:))])
        
    disp(nodes_names);    
   
    num_nodes=size_x(2);

    disp(['number of nodes is  ' num2str(num_nodes)]);
    disp(A);
    disp(['number of timepoints is  ' num2str(size_x(1))]);
    
    
%    A=ones(num_nodes);

    B=zeros(num_nodes,num_nodes);
    C=zeros(num_nodes,1);
   
	for reg = 1:num_nodes
    		DCM.Y.y(:,reg)  = input_data(:,reg);
    		DCM.Y.name{reg} = nodes_names{reg};
    		DCM.delays(reg,1) = pars(1)/2;
	end

    DCM.n          = size_x(2);
    DCM.v          = size_x(1);

    DCM.Y.dt       = pars(1);
   
    DCM.Y.Q        = spm_Ce(ones(1,DCM.n)*DCM.v);
    DCM.U.name     = {'null'};
    DCM.U.u        = zeros(DCM.n,1);

    DCM.TE         = pars(2);

    DCM.options.nonlinear  = 0;
    DCM.options.two_state  = 0;
    DCM.options.stochastic = 0;
    DCM.options.centre     = 1;
    DCM.options.endogenous = 1;
    DCM.options.nograph    = 1;
    DCM.options.maxnodes = 128;

    DCM.a          = A;
    DCM.b          = B;
    DCM.c          = C;
    DCM.d          = zeros(num_nodes,num_nodes,1);  % "0" for non-linear DCM

	% Assign an explicit temporary output path for SPM12.
	% Avoid creating date-named DCM files in the repository root.
	DCM.name = [tempname, '.mat'];

	[curr_DCM] = spm_dcm_fmri_csd(DCM);

	% Remove the temporary file written automatically by SPM12.
	if isfile(DCM.name)
	    delete(DCM.name);
	end



end
