function eco_check(x, name, integerOnly)
% Validate a finite, nonnegative, real scalar. Zero is allowed.
if nargin < 3, integerOnly = false; end
if ~isnumeric(x) || ~isreal(x) || ~isscalar(x) || ~isfinite(x) || x < 0
    error('Ecomaxx:InvalidInput','%s must be a finite nonnegative real scalar.',name);
end
if integerOnly && x ~= floor(x)
    error('Ecomaxx:InvalidInput','%s must be a whole number.',name);
end
end
