%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Projecting on a hyperbolicty cone using DDS.
%% Comparing DDS and Frank-Wolf

%% Copyright (c) 2025, by
%% Mehdi Karimi
%% Levent Tuncel
%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% By running this function, the code solves the projection problem as
% describes in the function hyper_proj_DDS using DDS. The hyperbolic
% polynomials are created using the Vamos like metroids.


clearvars Z A b cons;
%% Set up the required paths

scriptDir = fileparts(mfilename('fullpath'));
scriptDir_table = fileparts(scriptDir);

addpath(scriptDir_table);
addpath(scriptDir);

  NK=[   20;
         50;
         100;
         200;
         500;
         1000;
         2000;
         3000;
     ];

%% Table settings

table_num = 3;
num_columns = 7;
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
    n = NK(it);
    deg = 4; 
    fprintf('\nTable 3, Row %d of %d: n = %d, degree = %d\n', ...
        it, size(NK,1), n, deg);

    iter_c = [];
    time_DDS = [];

    scriptDir = fileparts(mfilename('fullpath'));
    filename = fullfile(scriptDir, sprintf('c_%d.mat', n));
    load(filename, 'C');

    for it2=1:n_test
        fprintf('\nInstance %d of %d\n', it2, n_test);
        x_p = C{it2};
    
    
        poly = generate_vamos_like_slp(n/2);
        e_dir = ones(n,1);
        [x,y,info] = hyper_proj_DDS(x_p,poly,e_dir,n,deg);
    
    
        % cons{1,1}='HB';
        % 
        % %%% here we set the parameters of the polynomial. 
        % num_var= n; % The number of variables in the polynomial.
        % degree=deg; % degree of polynomials. 
        % 
        % 
        % cons{1,2}=[num_var]; 
        % % cons{1,4}='monomial'; % shows the format of the polynomial
        % cons{1,4}='straight_line';
        % % cons{1,3} =  generate_ek_slp(num_var, degree);   
        % cons{1,3} = generate_vamos_like_slp(num_var/2);
        % % cons{1,3} = generate_ek_slp(num_var, degree); 
        % % cons{1,3} = generate_comp_char(rand(num_var_out,num_var), ones(num_var,1), poly);   % lin2slp(rand(5,num_var));
        % cons{1,5}=ones(num_var,1); % a vector in the interior on the hyperbolicity cone defined by p(x) >= 0. 
        % 
        % 
        % A{1,1}=[speye(num_var) zeros(num_var,1)];
        % b{1,1}=zeros(num_var,1); 
        % 
        % 
        % cons{2,1}='SOCP';
        % cons{2,2}=[num_var];
        % 
        % 
        % A{2,1}=[zeros(1,num_var)  1;   speye(num_var)  zeros(num_var,1)];
        % % b{2,1}=[0;randn(num_var,1)];
        % b{2,1}=[0;-x_p];
        % c=[zeros(num_var,1); 1];
        % 
        % [x,y,info]=DDS(c,A,b,cons);
        
      
        iter_c = [iter_c info.iter];
        time_DDS = [time_DDS info.time];
        
    end

        results(it,:) = [n/2, n, nchoosek(n,4)-n-2, ...
                 mean(iter_c), std(iter_c), ...
                 mean(time_DDS), std(time_DDS)];

        fprintf(fid, '  %d  & %d  &  %d    &  %.1f$\\pm$%.1f &  %.2f$\\pm$%.2f   \\\\ \\hline\n', ...
        results(it,:));
  
end
fclose(fid);

%% Create MATLAB table

T3 = array2table(results(row_indices,:), 'VariableNames', ...
    {'m', '# of variables', '# of monomials', ...
     'Mean iterations', 'Std iterations', ...
     'Mean time (s)', 'Std time (s)'});

% Add experiment numbers
T3 = addvars(T3, row_indices(:), ...
    'Before', 1, 'NewVariableNames', 'No.');

% Display the table in the MATLAB command window
fprintf('\n============================================\n');
fprintf('Final results for Table 3: Vamos-like cones\n');
fprintf('============================================\n\n');

disp(T3);

% Save CSV file
writetable(T3, ...
    fullfile(resultsDir, [base_filename '.csv']));

% Save MATLAB table
save(fullfile(resultsDir, [base_filename '.mat']), 'T3');
