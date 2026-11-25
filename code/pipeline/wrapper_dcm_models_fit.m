function [curr_DCM]=wrapper_dcm_models_fit(subject_path,curr_index,root_ds)
% This is the wrapper function which envokes another MATLAB function spdcm_model_fit_main_single_subject.m
% Input arguments:  
% subject_path -- the path to a file comprising the set of BOLD signals for
% the chosen subject 
% curr_index -- subid for the chosen subject
% root_ds -- the root path for the current superdataset
%
% Output: 
% curr_DCM -- MATLAB structure comprising bolds signals, DCM connectivity matrix
% as well as all other parameters used during the DCM modeling
% matrix -- csv-file comrising DCM connectivity matrix

restoredefaultpath;
rehash toolboxcache;

% -------------------------------------------------------------------------
% SPM12
% -------------------------------------------------------------------------

spm12_path = getenv('SPM12_PATH');

if isempty(spm12_path)
    error('SPM12_PATH is not defined. Set it in the pipeline configuration and pass it to the HTCondor execution environment.');
end

if ~isfolder(spm12_path)
    error('SPM12 directory does not exist: %s', spm12_path);
end

addpath(genpath(spm12_path));

fprintf('Using SPM12 from: %s\n', spm12_path);


disp(root_ds);

cwd=pwd;
path_networks=fullfile(cwd, 'code', 'pipeline');
addpath(path_networks);

csvfile=fullfile(path_networks,'current_network.csv');
opts = detectImportOptions(csvfile, 'Delimiter',';');
opts.RowNamesColumn = 1;
T = readtable(csvfile, opts);

nodes_names=T.Label;
suffix=cell2mat(T.suffix(1));

curr_name=fullfile(cwd,subject_path);

disp(curr_name);

input_parameters=fullfile(path_networks,'dcm_models_fit_parameters.txt');
pars=load(input_parameters);		%Loading TR and TE parameters

xx=load(curr_name);
input_data=xx.roi_ts_all;
num_signal_nodes = size(input_data, 2);
num_label_nodes  = numel(nodes_names);

fprintf('Number of BOLD-signal columns: %d\n', num_signal_nodes);
fprintf('Number of configured nodes:    %d\n', num_label_nodes);

if num_signal_nodes ~= num_label_nodes
    error(['Network/input mismatch: the BOLD input contains %d columns, ' ...
           'but current_network.csv defines %d nodes. Input file: %s'], ...
           num_signal_nodes, num_label_nodes, curr_name);
end


num_nodes=num_label_nodes;
disp(num_nodes);

A=ones(num_nodes,num_nodes);
output_folder1='dcm_output/dcm_models';
output_path1=fullfile(root_ds,output_folder1);
output_folder2='dcm_output/dcm_matrices';
output_path2=fullfile(root_ds,output_folder2);

if ~isfolder(output_path1)
    [ok, msg, msgid] = mkdir(output_path1);

    if ~ok
        error('Failed to create DCM model directory "%s": %s [%s]', ...
              output_path1, msg, msgid);
    end
end

if ~isfolder(output_path2)
    [ok, msg, msgid] = mkdir(output_path2);

    if ~ok
        error('Failed to create DCM matrix directory "%s": %s [%s]', ...
              output_path2, msg, msgid);
    end
end

fprintf('DCM model output directory:  %s\n', output_path1);
fprintf('DCM matrix output directory: %s\n', output_path2);


 [curr_DCM]=spdcm_model_fit(A,input_data,nodes_names,pars);
 A_matrix=curr_DCM.Ep.A;

%    output_filename=['spDCM_' curr_index prefix_name file_suffix '_model.mat'];
    output_filename1=['spDCM_' curr_index suffix '_model.mat'];
    output_filename2=['spDCM_' curr_index suffix '_Amatrix.csv'];
    output_filename3=['spDCM_' curr_index suffix '_model.json'];

	outf1=fullfile(output_path1,output_filename1);disp(outf1);
	outf2=fullfile(output_path2,output_filename2);disp(outf2);
	outf3=fullfile(output_path1,output_filename3);disp(outf3);


	if ~isfolder(fileparts(outf1))
    		error('Parent directory for DCM model does not exist: %s', ...
          	fileparts(outf1));
	end

	if ~isfolder(fileparts(outf2))
    		error('Parent directory for A matrix does not exist: %s', ...
          	fileparts(outf2));
	end

	if ~isfolder(fileparts(outf3))
    		error('Parent directory for JSON sidecar does not exist: %s', ...
          	fileparts(outf3));
	end

	save(outf1, 'curr_DCM');
	writematrix(A_matrix, outf2, "FileType", "auto");
	

	network_name = regexprep(suffix, '^_', '');
	write_dcm_provenance_json(outf3,curr_index,network_name,curr_name,outf1,A_matrix,pars);

    clear DCM;

end
