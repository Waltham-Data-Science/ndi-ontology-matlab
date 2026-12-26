function list = structList(value)
% STRUCTLIST - A decoded JSON list of objects as a 1xN cell array of structs.
%
%   LIST = ndi.ontology.structList(VALUE)
%
%   jsondecode returns a list of objects as a struct array when the
%   objects have the same fields and as a cell array when they do not;
%   this returns both as a cell array, one struct per element. Anything
%   else (JSON null) gives {}.
    if isstruct(value)
        list = reshape(num2cell(value), 1, []);
    elseif iscell(value)
        list = reshape(value(cellfun(@isstruct, value)), 1, []);
    else
        list = {};
    end
end
