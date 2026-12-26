function body = readWebText(url, source, accept, query)
% READWEBTEXT - Read a web resource as text for an identifier lookup.
%
%   BODY = ndi.ontology.readWebText(URL, SOURCE, ACCEPT, QUERY)
%
%   Reads URL (with the name/value pairs in the cell array QUERY, if any)
%   and returns the response body as character text. ACCEPT is the Accept
%   header (default 'application/json'). Requests name this toolbox in
%   their User-Agent (Software Heritage refuses requests without one; no
%   contact details are sent). A response of 429 (too many requests, as
%   NCBI E-utilities send beyond three requests a second) is retried once
%   after a second.
%
%   Errors are raised as ndi:ontology:<SOURCE>:NotFound for a 404 and
%   410, and ndi:ontology:<SOURCE>:APIError otherwise, with the web error
%   attached as the cause.
    arguments
        url (1,:) char
        source (1,:) char
        accept (1,:) char = 'application/json'
        query cell = {}
    end
    opts = weboptions('Timeout', 30, 'ContentType', 'text', ...
        'UserAgent', 'ndi-ontology-matlab (https://github.com/Waltham-Data-Science/ndi-ontology-matlab)', ...
        'HeaderFields', {'Accept', accept});
    for attempt = 1:2
        try
            body = webread(url, query{:}, opts);
            body = char(body);
            return;
        catch ME
            status = httpStatus(ME);
            if status == 429 && attempt == 1
                pause(1.1);
                continue;
            end
            if any(status == [404 410])
                baseME = MException(['ndi:ontology:' source ':NotFound'], ...
                    '%s has no record at %s.', source, url);
            else
                baseME = MException(['ndi:ontology:' source ':APIError'], ...
                    'The %s request to %s failed: %s', source, url, ME.message);
            end
            baseME = addCause(baseME, ME);
            throw(baseME);
        end
    end
end

function status = httpStatus(ME)
    % The HTTP status of a webread error (MATLAB:webservices:HTTP404StatusCodeError), or 0.
    status = 0;
    tok = regexp(ME.identifier, 'HTTP(\d{3})', 'tokens', 'once');
    if isempty(tok)
        tok = regexp(ME.message, 'status (\d{3})', 'tokens', 'once', 'ignorecase');
    end
    if ~isempty(tok)
        status = str2double(tok{1});
    end
end
