function
[curr_DCM]=wrapper_dcm_models_fit_np(subject_path,curr_index,network,root_ds,numpoints)
% This is the wrapper function which envokes another MATLAB function spdcm_model_fit_main_single_subject.m
% Input arguments:  
% subject_path -- the path to a file comprising the set of BOLD signals for
% the chosen subject 
% curr_index -- subid for the chosen subject
% network -- network label
% root_ds -- the root path for the current superdataset
%
% Output: 
% curr_DCM -- MATLAB structure comprising bolds signals, DCM connectivity matrix
% as well as all other parameters used during the DCM modeling
% matrix -- csv-file comrising DCM connectivity matrix

restoredefaultpath;
rehash toolboxcache;

spm12_path = getenv('SPM12_PATH');

if isempty(spm12_path)
    error('SPM12_PATH is not defined. Set it in the pipeline configuration and pass it to the HTCondor execution environment.');
end

if ~isfolder(spm12_path)
    error('SPM12 directory does not exist: %s', spm12_path);
end

addpath(genpath(spm12_path));
fprintf('Using SPM12 from: %s\n', spm12_path);


path_root_superdataset=root_ds;
disp(path_root_superdataset);

cwd=pwd;
curr_name=fullfile(cwd,subject_path);

disp(curr_name);

input_file_parameters='code/pipeline/dcm_models_fit_parameters.txt';

pars=load(input_file_parameters);		%Loading TR and TE parameters


switch network
    case 'emdn'
    input_file_roi_labels='code/pipeline/eMDN_ROI_labels.txt';
    nodes_names=readcell(input_file_roi_labels);
    xx=load(curr_name);
    input_data=xx.roi_ts_all(1:numpoints,13:end);
    prefix_name='_emdn';
    file_suffix=['_' num2str(numpoints)];

    case 'esad'
    input_file_roi_labels='code/pipeline/eSAD_ROI_labels.txt';
    nodes_names=readcell(input_file_roi_labels);
    xx=load(curr_name);
    input_data=xx.roi_ts_all(:,1:12);
    prefix_name='_esad';
    file_suffix=['_' num2str(numpoints)];

    case 'emdn_esad'
    input_file_roi_labels='code/pipeline/ROI_labels.txt';
    nodes_names=readcell(input_file_roi_labels);
    xx=load(curr_name);
    input_data=xx.roi_ts_all(:,1:end);
    prefix_name='_emdn_esad';
    file_suffix=['_' num2str(numpoints)];

end


num_nodes=numel(nodes_names);
disp(num_nodes);

A=ones(num_nodes,num_nodes);
output_folder1='dcm_output/dcm_models';
output_path1=fullfile(root_ds,output_folder1);

    if ~exist(output_path1, 'dir')
       mkdir(output_path1)
    end

 [curr_DCM]=spdcm_model_fit_np(A,input_data,nodes_names,pars,numpoints);

    output_filename=['spDCM_' curr_index prefix_name file_suffix '_model.mat'];

	outf1=fullfile(output_path1,output_filename);disp(outf1);

	
    save(outf1,'curr_DCM');

    clear DCM;

end
