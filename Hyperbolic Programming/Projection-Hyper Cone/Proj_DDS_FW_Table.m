%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Projecting on a hyperbolicty cone using DDS.
%% Comparing DDS and Frank-Wolf

%% Copyright (c) 2026, by
%% Mehdi Karimi
%% Levent Tuncel
%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% By running this function, the code solves the projection problem as
% describes in the function hyper_proj_DDS using both FW and DDS. The FW
% code is from the paper 
%     "Projection onto hyperbolicity cones and beyond: a dual Frank-Wolfe approach"
% by Takayuki Nagano, Bruno F. Lourenço and Akiko Takeda.
% The parameters (n,k) of the elemetary symmetric polynomials are given in
% the matrix NK. 


 clearvars Z A b cons;
 %% Set up the required paths

scriptDir = fileparts(mfilename('fullpath'));
scriptDir_table = fileparts(scriptDir);

addpath(scriptDir_table);
addpath(scriptDir);

 NK=[  20   5;  
       20   10;
       20   15;
       50   10;
       50   25;
       50   30;
       50   40;
       100  10;
       100  20;
       100  30;
       100  40;
       200  10;
       200  20;
       200  30;
       200  40;
       500  10;
       500  20;
       500  30;
       500  40;
       1000 10;
       1000 20;
       1000 30;
       1000 40
    ];

 %% Table settings

table_num = 2;
num_columns = 14;
total_rows = size(NK,1);

%% Determine the rows to generate

if ~exist('selected_rows', 'var') || isequal(selected_rows, 0)

    row_indices = 1:total_rows;

    % Generate a smaller table if short_version is enabled
    if exist('short_version', 'var') && short_version
        row_indices = 1:min(2,total_rows);
    end

else

    row_indices = selected_rows(:)';

    assert(all(row_indices >= 1 & ...
               row_indices <= total_rows & ...
               row_indices == floor(row_indices)), ...
           'Selected row number is outside the table range.');

end

%% Set up the output directory

if ~exist('scriptDir_table', 'var')
    scriptDir_table = fileparts(mfilename('fullpath'));
end

if ~exist('resultsDir', 'var')
    resultsDir = fullfile(scriptDir_table, 'Results');
end

if ~isfolder(resultsDir)
    mkdir(resultsDir);
end

%% Determine the output filename

base_filename = get_table_filename( ...
    table_num, row_indices, total_rows);

outfile = fullfile(resultsDir, [base_filename '.txt']);

fid = fopen(outfile, 'w');

assert(fid ~= -1, 'Unable to open the output file.');

%% Storage for numerical results

results = NaN(numel(row_indices), num_columns);

n_test = 10;

for r = 1:length(row_indices)

    it = row_indices(r);

    fprintf('\nGenerating paper row %d\n', it);
    iter_c = [];
    time_DDS = [];
    time_FW_1 = [];
    time_FW_2 = [];
    err_1 = [];
    err_2 = [];
    
    num_var = NK(it,1);
    deg = NK(it,2);
    scriptDir = fileparts(mfilename('fullpath'));
    filename = fullfile(scriptDir, sprintf('c_%d_%d.mat', num_var, deg));
    load(filename, 'C');

    flag_FW = 1; %  will change to zero if FW fails in one of the instances. 

    for it2=1:n_test
        x_p = C{it2};
        clearvars p opts
        p{1}.type = "symmetric";
        p{1}.deg = deg;
        p{1}.index = 1:num_var;
        opts.stop.max_time = 1000
        e = ones(num_var,1);

        fprintf('Running the FW algorithm ... \n');
        try
            opts.stop.gap_tol = 1e-2; %This is the default FW gap tolerance
            [z1,status1] = poly_proj(x_p,p,e,opts);
            opts.stop.gap_tol = 1e-4; 
            [z2,status2] = poly_proj(x_p,p,e,opts);
        catch ME
            % ---- FW fails ----
            fprintf('Error in FW algorithm (n=%d, k=%d): %s\n', num_var, deg, ME.message);
            flag_FW = 0;
        end
        
        poly = generate_ek_slp(num_var, deg);
        e_dir = ones(num_var,1);
        [x,y,info] = hyper_proj_DDS(x_p,poly,e_dir,num_var,deg);
        
        if flag_FW  == 1
            time_FW_1 = [time_FW_1 status1.time];
            err_1 = [err_1 max(abs(z1-x(1:num_var)))];
            time_FW_2 = [time_FW_2 status2.time];
            err_2 = [err_2 max(abs(z2-x(1:num_var)))];
        end
        iter_c = [iter_c info.iter];
        time_DDS = [time_DDS info.time];
        
    end

   
    % Store problem parameters
    results(it,1:2) = [num_var, deg];
    
    % Store DDS results
    results(it,11:14) = [mean(iter_c), std(iter_c), ...
                         mean(time_DDS), std(time_DDS)];
    
    if flag_FW ~= 0
    
        % Store FW results
        results(it,3:10) = ...
            [mean(time_FW_1), std(time_FW_1), ...
             mean(err_1), std(err_1), ...
             mean(time_FW_2), std(time_FW_2), ...
             mean(err_2), std(err_2)];
    
        FW_status{it} = 'Success';
    
        % Generate LaTeX row
        fprintf(fid, ['(%d,%d)' ...
            '& %.2f$\\pm$%.2f & %.2e$\\pm$%.2e ' ...
            '& %.2f$\\pm$%.2f & %.2e$\\pm$%.2e ' ...
            '& %.1f$\\pm$%.1f & %.2f$\\pm$%.2f ' ...
            '\\\\ \\hline\n'], results(it,:));
    
    else
    
        FW_status{it} = 'Failure';
    
        % Generate LaTeX row for FW failure
        fprintf(fid, ['(%d,%d)  ' ...
            '& \\multicolumn{2}{|c|}{Numerical Failure} ' ...
            '& \\multicolumn{2}{|c|}{Numerical Failure} ' ...
            '& %.1f$\\pm$%.1f & %.2f$\\pm$%.2f ' ...
            '\\\\ \\hline\n'], results(it,[1:2,11:14]));
    
    end
    
    
end
fclose(fid);

%% Create MATLAB table

T2 = array2table(results(row_indices,:), 'VariableNames', ...
    {'n', 'k', ...
     'FW Mean Time (1e-2)', ...
     'FW Std Time (1e-2)', ...
     'FW Mean Error (1e-2)', ...
     'FW Std Error (1e-2)', ...
     'FW Mean Time (1e-4)', ...
     'FW Std Time (1e-4)', ...
     'FW Mean Error (1e-4)', ...
     'FW Std Error (1e-4)', ...
     'DDS Mean Iterations', ...
     'DDS Std Iterations', ...
     'DDS Mean Time', ...
     'DDS Std Time'});

% Add experiment numbers
T2 = addvars(T2, row_indices(:), ...
    'Before', 1, 'NewVariableNames', 'No.');

% Display the table
fprintf('\n====================================================\n');
fprintf('Final results for Table 2\n');
fprintf('====================================================\n\n');

disp(T2);

% Save CSV file
writetable(T2, ...
    fullfile(resultsDir, [base_filename '.csv']));

% Save MATLAB table
save(fullfile(resultsDir, [base_filename '.mat']), 'T2');

