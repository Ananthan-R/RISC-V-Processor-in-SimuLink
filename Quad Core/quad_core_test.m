% =========================================================================
% LOAD_4_CORE_TEST.M
% This script loads a "daisy-chain" test program onto the 4-core system
% to verify the bus arbiter, shared memory, and IPI controller.
% =========================================================================

disp('Loading programs for 4-core daisy-chain test...');
MODEL_NAME = 'quad_core'; % <<<--- REPLACE THIS WITH YOUR MODEL's FILENAME

%% --- Program for Core 0 ---
% Writes '1', signals Core 1, then waits for a signal from Core 3.
hex_code_core0 = {
    'FFFF02B7',  % lui  x5, 0xFFFF0 (IPI Base Address)
    '0042A223',  % sw   x0, 4(x5)   (Signal Core 1)
    '00100313',  % addi x6, x0, 1
    '00602023',  % sw   x6, 0(x0)
    '0042A223',  % sw   x0, 4(x5)   (Signal Core 1)
    '0000006F'   % WAIT: jal x0, WAIT
};

%% --- Program for Core 1 ---
% Waits for Core 0, reads, increments, writes, signals Core 2.
hex_code_core1 = {
    'FFFF02B7',  % lui  x5, 0xFFFF0 (IPI Base Address)
    '0000006F',  % WAIT: jal x0, WAIT
    '00002383',  % lw   x7, 0(x0)
    '00138313',  % addi x6, x7, 1
    '00602023',  % sw   x6, 0(x0)
    '0082A223',  % sw   x0, 8(x5)   (Signal Core 2)
    'FE9FF06F'   % jal  x0, WAIT
};

%% --- Program for Core 2 ---
% Waits for Core 1, reads, increments, writes, signals Core 3.
hex_code_core2 = {
    'FFFF02B7',  % lui  x5, 0xFFFF0 (IPI Base Address)
    '0000006F',  % WAIT: jal x0, WAIT
    '00002383',  % lw   x7, 0(x0)
    '00138313',  % addi x6, x7, 1
    '00602023',  % sw   x6, 0(x0)
    '00C2A223',  % sw   x0, 12(x5)  (Signal Core 3)
    'FE9FF06F'   % jal  x0, WAIT
};

%% --- Program for Core 3 ---
% Waits for Core 2, reads, increments, writes, signals Core 0.
hex_code_core3 = {
    'FFFF02B7',  % lui  x5, 0xFFFF0 (IPI Base Address)
    '0000006F',  % WAIT: jal x0, WAIT
    '00002383',  % lw   x7, 0(x0)
    '00138313',  % addi x6, x7, 1
    '00602023',  % sw   x6, 0(x0)
    '0002A023',  % sw   x0, 0(x5)   (Signal Core 0)
    'FE9FF06F'   % jal  x0, WAIT
};

% --- Cell array to hold all programs and block names ---
all_cores_programs = {hex_code_core0, hex_code_core1, hex_code_core2, hex_code_core3};
all_block_names = {'Instruction_Memory_0', 'Instruction_Memory_1', 'Instruction_Memory_2', 'Instruction_Memory_3'};

% --- Loop to load each program into its respective memory block ---
for i = 1:4
    core_num = i - 1;
    
    % Convert hex to decimal
    machine_code = hex2dec(all_cores_programs{i});
    
    % Find the block
    block_path_cell = find_system(MODEL_NAME, 'Name', all_block_names{i});
    
    % Error Checking
    if isempty(block_path_cell)
        error('Could not find block named "%s" in model "%s". Please check names.', all_block_names{i}, MODEL_NAME);
    else
        block_path = block_path_cell{1}; 
        set_param(block_path, 'Table', mat2str(machine_code));
        fprintf('Core %d program loaded successfully into %s.\n', core_num, all_block_names{i});
    end
end

disp('--- All programs loaded. Ready for simulation. ---');