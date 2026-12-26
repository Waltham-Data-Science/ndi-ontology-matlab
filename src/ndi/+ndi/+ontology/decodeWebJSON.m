function data = decodeWebJSON(body, source)
% DECODEWEBJSON - Decode a JSON response body for an identifier lookup.
%
%   DATA = ndi.ontology.decodeWebJSON(BODY, SOURCE)
%
%   BODY is JSON text, or an already decoded struct (returned unchanged).
%   Raises ndi:ontology:<SOURCE>:ParseError if BODY is not valid JSON.
    if isstruct(body) || iscell(body)
        data = body;
        return;
    end
    try
        data = jsondecode(char(body));
    catch ME
        baseME = MException(['ndi:ontology:' source ':ParseError'], ...
            'The %s response is not valid JSON.', source);
        baseME = addCause(baseME, ME);
        throw(baseME);
    end
end
