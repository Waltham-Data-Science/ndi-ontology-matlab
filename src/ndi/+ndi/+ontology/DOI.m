% Location: +ndi/+ontology/DOI.m
classdef DOI < ndi.ontology
% DOI - NDI Ontology object for Digital Object Identifiers, e.g.
% 'doi:10.1006/jmbi.1998.2354'.
%   Inherits from ndi.ontology and implements lookupTermOrID for DOIs.
%
%   The record is read by DOI content negotiation: https://doi.org/<DOI>
%   asked for CSL JSON (application/vnd.citationstyles.csl+json), which
%   the registration agency (Crossref, DataCite, ...) answers. No key is
%   needed. The NAME is the work's title; the DEFINITION is a short
%   citation (authors, year, venue; ndi.ontology.shortCitation), never the
%   abstract (Jess Haley, 2026-12-26; ndi-ontology-matlab#23). Lookup is
%   by DOI only: a title is not searched.
%
%   Usage example:
%       [id, name, ~, def] = ndi.ontology.lookup('doi:10.1021/bi981215c');
%       % id = 'doi:10.1021/bi981215c'
%       % name = 'Stability of Trimeric OmpF Porin: The Contributions of the Latching Loop L2'
%       %        (as Crossref holds it, with a thin space after the colon)
%       % def = 'Phale PS et al. (1998). Biochemistry.'
%
%   See also: https://www.doi.org/the-identifier/resources/handbook,
%             https://citation.crosscite.org/docs.html

    properties (Constant)
        RESOLVER_URL = 'https://doi.org/';
        CSL_JSON = 'application/vnd.citationstyles.csl+json';
    end

    methods
        function obj = DOI()
            % DOI - Constructor for the DOI lookup object.
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up a DOI.
            %
            %   TERM_OR_ID_OR_NAME is the part after the 'doi:' prefix
            %   ('10.1006/jmbi.1998.2354'); a https://doi.org/ form is
            %   accepted too.
            arguments
                obj (1,1) ndi.ontology.DOI %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end
            doi = ndi.ontology.DOI.normalize(term_or_id_or_name);
            body = ndi.ontology.readWebText( ...
                [ndi.ontology.DOI.RESOLVER_URL ndi.ontology.DOI.encodePath(doi)], ...
                'DOI', ndi.ontology.DOI.CSL_JSON);
            [id, name, definition, synonyms] = ndi.ontology.DOI.parseCSL(body, doi);
        end % function lookupTermOrID
    end % methods

    methods (Static)
        function doi = normalize(value)
            % NORMALIZE - The DOI in VALUE, without a 'doi:' or https://doi.org/ prefix.
            %   Raises ndi:ontology:DOI:InvalidID if VALUE is not a DOI.
            doi = strtrim(char(value));
            doi = regexprep(doi, '^(https?://(dx\.)?doi\.org/|doi:)', '', 'ignorecase');
            if isempty(regexp(doi, '^10\.\d{2,9}/\S+$', 'once'))
                error('ndi:ontology:DOI:InvalidID', ...
                    '"%s" is not a DOI (10.<registrant>/<suffix>); DOIs are looked up by DOI, not by title.', doi);
            end
        end

        function p = encodePath(doi)
            % ENCODEPATH - DOI percent-encoded for a URL path ('/' is kept).
            parts = cell(1, numel(doi));
            for k = 1:numel(doi)
                c = doi(k);
                if (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || ...
                        (c >= '0' && c <= '9') || any(c == '-._~/')
                    parts{k} = c;
                else
                    parts{k} = sprintf('%%%02X', unicode2native(c, 'UTF-8'));
                end
            end
            p = [parts{:}];
        end

        function [id, name, definition, synonyms] = parseCSL(body, doi)
            % PARSECSL - ID, title, short citation and synonyms from a CSL
            %   JSON record (text or decoded struct) for DOI.
            %   Public so the parsing can be tested without the network.
            data = ndi.ontology.decodeWebJSON(body, 'DOI');
            if ~isstruct(data) || ~isscalar(data)
                error('ndi:ontology:DOI:ParseError', 'The CSL JSON record for %s is not an object.', doi);
            end
            id = ['doi:' doi];
            name = '';
            if isfield(data, 'title')
                name = ndi.ontology.firstText(data.title);
            end
            if isempty(name)
                error('ndi:ontology:DOI:TermNotFound', 'The record for doi:%s has no title.', doi);
            end
            authors = {};
            if isfield(data, 'author')
                authors = ndi.ontology.DOI.cslNames(data.author);
            end
            year = ndi.ontology.DOI.cslYear(data);
            venue = '';
            if isfield(data, 'container_title')
                venue = ndi.ontology.firstText(data.container_title);
            end
            if isempty(venue) && isfield(data, 'publisher')
                venue = ndi.ontology.firstText(data.publisher);
            end
            definition = ndi.ontology.shortCitation(authors, year, venue);
            synonyms = {};
            if isfield(data, 'title_short')
                synonyms = ndi.ontology.textList(data.title_short);
                synonyms = synonyms(~strcmpi(synonyms, name));
            end
        end

        function names = cslNames(authorList)
            % CSLNAMES - CSL name objects as 'Family GI' ('Turner BG'), or the
            %   literal name when there is no family name.
            entries = ndi.ontology.structList(authorList);
            names = cell(1, numel(entries));
            for k = 1:numel(entries)
                a = entries{k};
                family = '';
                given = '';
                if isfield(a, 'family'), family = ndi.ontology.firstText(a.family); end
                if isfield(a, 'given'), given = ndi.ontology.firstText(a.given); end
                if ~isempty(family)
                    names{k} = strtrim([family ' ' ndi.ontology.DOI.initials(given)]);
                elseif isfield(a, 'literal')
                    names{k} = ndi.ontology.firstText(a.literal);
                elseif isfield(a, 'name')
                    names{k} = ndi.ontology.firstText(a.name);
                else
                    names{k} = given;
                end
            end
            names = names(~cellfun('isempty', names));
        end

        function s = initials(given)
            % INITIALS - 'Brian G' -> 'BG', 'J. S.' -> 'JS', 'Jean-Paul' -> 'JP'.
            words = regexp(char(given), '[^\s.\-]+', 'match');
            s = upper(cellfun(@(w) w(1), words));
            if isempty(s), s = ''; end
        end

        function year = cslYear(data)
            % CSLYEAR - The year of a CSL record: issued, else published,
            %   published-print, published-online. [] if none.
            year = [];
            fields = {'issued', 'published', 'published_print', 'published_online'};
            for f = 1:numel(fields)
                if isfield(data, fields{f}) && isstruct(data.(fields{f})) ...
                        && isfield(data.(fields{f}), 'date_parts')
                    dp = data.(fields{f}).date_parts;
                    while iscell(dp) && ~isempty(dp)
                        dp = dp{1};
                    end
                    if isnumeric(dp) && ~isempty(dp) && isfinite(dp(1))
                        year = dp(1);
                        return;
                    end
                end
            end
        end
    end % methods (Static)
end % classdef DOI
