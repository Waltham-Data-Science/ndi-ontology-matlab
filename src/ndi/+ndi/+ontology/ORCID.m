% Location: +ndi/+ontology/ORCID.m
classdef ORCID < ndi.ontology
% ORCID - NDI Ontology object for ORCID iDs (people), e.g.
% 'ORCID:0000-0002-1825-0097'.
%   Inherits from ndi.ontology and implements lookupTermOrID for ORCID iDs.
%
%   The record is read from the ORCID public API
%   (https://pub.orcid.org/v3.0/<iD>/person), which needs no key. The
%   NAME is the person's public name: the published (credit) name if
%   there is one, otherwise given and family names. Other public names
%   are returned as SYNONYMS. The DEFINITION is empty: a person has no
%   citation. Lookup is by iD only; a record with no public name is an
%   error.
%
%   Usage example:
%       [id, name] = ndi.ontology.lookup('ORCID:0000-0002-1825-0097');
%       % id = 'ORCID:0000-0002-1825-0097', name = 'Josiah Carberry'
%
%   See also: https://info.orcid.org/documentation/api-tutorials/

    properties (Constant)
        API_URL = 'https://pub.orcid.org/v3.0/';
    end

    methods
        function obj = ORCID()
            % ORCID - Constructor for the ORCID lookup object.
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up an ORCID iD ('0000-0002-1825-0097').
            arguments
                obj (1,1) ndi.ontology.ORCID %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end
            orcid = ndi.ontology.ORCID.normalize(term_or_id_or_name);
            body = ndi.ontology.readWebText([ndi.ontology.ORCID.API_URL orcid '/person'], 'ORCID');
            [id, name, definition, synonyms] = ndi.ontology.ORCID.parsePerson(body, orcid);
        end % function lookupTermOrID
    end % methods

    methods (Static)
        function orcid = normalize(value)
            % NORMALIZE - The 16-character iD in VALUE (an https://orcid.org/ form is accepted).
            orcid = upper(strtrim(char(value)));
            orcid = regexprep(orcid, '^(HTTPS?://(WWW\.)?ORCID\.ORG/|ORCID:)', '');
            if isempty(regexp(orcid, '^\d{4}-\d{4}-\d{4}-\d{3}[\dX]$', 'once'))
                error('ndi:ontology:ORCID:InvalidID', ...
                    '"%s" is not an ORCID iD (0000-0000-0000-000X); people are looked up by iD, not by name.', orcid);
            end
        end

        function [id, name, definition, synonyms] = parsePerson(body, orcid)
            % PARSEPERSON - ID, public name and other names from an ORCID
            %   /person record (text or decoded struct).
            %   Public so the parsing can be tested without the network.
            data = ndi.ontology.decodeWebJSON(body, 'ORCID');
            if isfield(data, 'error_code') || isfield(data, 'response_code')
                error('ndi:ontology:ORCID:TermNotFound', 'ORCID iD %s was not found.', orcid);
            end
            id = ['ORCID:' orcid];
            name = '';
            definition = '';
            synonyms = {};
            if isfield(data, 'name') && isstruct(data.name)
                n = data.name;
                credit = ndi.ontology.ORCID.valueOf(n, 'credit_name');
                given = ndi.ontology.ORCID.valueOf(n, 'given_names');
                family = ndi.ontology.ORCID.valueOf(n, 'family_name');
                full = strtrim([given ' ' family]);
                if ~isempty(credit)
                    name = credit;
                    if ~isempty(full) && ~strcmpi(full, credit), synonyms{end+1} = full; end
                else
                    name = full;
                end
            end
            if isempty(name)
                error('ndi:ontology:ORCID:TermNotFound', 'ORCID iD %s has no public name.', orcid);
            end
            if isfield(data, 'other_names') && isstruct(data.other_names) ...
                    && isfield(data.other_names, 'other_name')
                others = ndi.ontology.structList(data.other_names.other_name);
                for k = 1:numel(others)
                    if isfield(others{k}, 'content')
                        s = ndi.ontology.firstText(others{k}.content);
                        if ~isempty(s) && ~strcmpi(s, name) && ~any(strcmpi(synonyms, s))
                            synonyms{end+1} = s; %#ok<AGROW>
                        end
                    end
                end
            end
        end

        function v = valueOf(s, field)
            % VALUEOF - s.(field).value as text, '' when absent or null.
            v = '';
            if isfield(s, field) && isstruct(s.(field)) && isfield(s.(field), 'value')
                v = ndi.ontology.firstText(s.(field).value);
            end
        end
    end % methods (Static)
end % classdef ORCID
