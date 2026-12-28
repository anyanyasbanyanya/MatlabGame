function results = build_ecomaxx()
    % Build the graphical application and return the installer input.
    assert(ispc && strcmp(computer('arch'),'win64'), 'Build on 64-bit Windows.');
    assert(~isempty(which('compiler.build.standaloneWindowsApplication')) && ...
        license('test','Compiler'), 'Install and license MATLAB Compiler.');

    root = fileparts(mfilename('fullpath'));
    oldFolder = pwd;
    oldPath = path;
    restoreFolder = onCleanup(@() cd(oldFolder));
    cd(root);
    restorePath = onCleanup(@() path(oldPath));
    addpath(root, fullfile(root,'locations'), fullfile(root,'engineering','models'));

    % Keep the same relative layout beside ecomaxx_game in the archive.
    maps = {'apartmentPXL.png','street.png','universityOverview.png','university.png'};
    assets = fullfile('assets','maps',maps);
    assert(all(isfile(assets)), 'One or more map PNGs are missing.');

    output = fullfile(root,'build','application');
    results = compiler.build.standaloneWindowsApplication('ecomaxx_game.m', ...
        'ExecutableName','Ecomaxx','OutputDir',output,'AdditionalFiles',assets);
    executable = fullfile(output,'Ecomaxx.exe');
    assert(isfile(executable), 'Expected executable missing at %s', executable);
    fprintf('Built %s\n',executable);
end
