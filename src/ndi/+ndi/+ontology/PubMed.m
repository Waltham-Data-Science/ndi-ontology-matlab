% Location: +ndi/+ontology/PubMed.m
classdef PubMed < ndi.ontology
% PubMed - NDI Ontology object for PubMed citations, written 'PMID:<n>'
% (also 'pubmed:<n>'), e.g. 'PMID:9843370'.
%   Inherits from ndi.ontology and implements lookupTermOrID for PMIDs.
%
%   The record is read from NCBI E-utilities esummary (db=pubmed,
%   retmode=json). No key is needed for up to three requests a second;
%   requests name this toolbox in the 'tool' parameter and send no
%   contact address. The NAME is the article title; the DEFINITION is a
%   short citation (authors, year, journal; ndi.ontology.shortCitation),
%   never the abstract (Jess Haley, 2026-12-26; ndi-ontology-matlab#23).
%   The article's other identifiers (doi, PMCID) are returned as
%   SYNONYMS. Lookup is by PMID only.
%
%   Usage example:
%       [id, name, ~, def] = ndi.ontology.lookup('PMID:9843370');
%       % id = 'PMID:9843370'
%       % name = 'Stability of trimeric OmpF porin: the contributions of the latching loop L2.'
%       % def = 'Phale PS et al. (1998). Biochemistry.'
%
%   See also: ndi.ontology.PMC, https://www.ncbi.nlm.nih.gov/books/NBK25499/

    properties (Constant)
        ESUMMARY_URL = 'https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esummary.fcgi';
        TOOL = 'ndi-ontology-matlab';
    end

    methods
        function obj = PubMed()
            % PubMed - Constructor for the PubMed lookup object.
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up a PMID (the digits after 'PMID:').
            arguments
                obj (1,1) ndi.ontology.PubMed %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end
            uid = regexprep(strtrim(char(term_or_id_or_name)), '^(PMID|pubmed):\s*', '', 'ignorecase');
            if isempty(regexp(uid, '^\d+$', 'once'))
                error('ndi:ontology:PubMed:InvalidID', ...
                    '"%s" is not a PMID (digits); PubMed is looked up by PMID, not by title.', uid);
            end
            body = ndi.ontology.PubMed.esummary('pubmed', uid, 'PubMed');
            [id, name, definition, synonyms] = ndi.ontology.PubMed.parseSummary(body, uid, 'PMID', 'PubMed');
        end % function lookupTermOrID
    end % methods

    methods (Static)
        function body = esummary(db, uid, source)
            % ESUMMARY - The esummary JSON text for UID in database DB.
            body = ndi.ontology.readWebText(ndi.ontology.PubMed.ESUMMARY_URL, source, ...
                'application/json', {'db', db, 'id', uid, 'retmode', 'json', ...
                'tool', ndi.ontology.PubMed.TOOL});
        end

        function [id, name, definition, synonyms] = parseSummary(body, uid, idPrefix, source)
            % PARSESUMMARY - ID, title, short citation and cross identifiers
            %   from an esummary response (text or decoded struct) for UID.
            %   IDPREFIX is how the ID is written: 'PMID' gives 'PMID:<uid>',
            %   'PMCID' gives 'PMCID:PMC<uid>'. SOURCE names the errors.
            %   Public so the parsing can be tested without the network.
            data = ndi.ontology.decodeWebJSON(body, source);
            if isfield(data, 'error')
                error(['ndi:ontology:' source ':APIError'], ...
                    'E-utilities answered with an error: %s', ndi.ontology.firstText(data.error));
            end
            rec = [];
            if isfield(data, 'result') && isstruct(data.result)
                fn = fieldnames(data.result);
                hit = fn(strcmp(fn, ['x' uid]) | strcmp(fn, uid));
                if ~isempty(hit)
                    rec = data.result.(hit{1});
                end
            end
            if isempty(rec) || ~isstruct(rec) || isfield(rec, 'error') || ~isfield(rec, 'title')
                error(['ndi:ontology:' source ':TermNotFound'], '%s %s was not found.', idPrefix, uid);
            end
            if strcmp(idPrefix, 'PMCID')
                id = ['PMCID:PMC' uid];
            else
                id = [idPrefix ':' uid];
            end
            name = ndi.ontology.firstText(rec.title);
            authors = {};
            if isfield(rec, 'authors')
                list = ndi.ontology.structList(rec.authors);
                for k = 1:numel(list)
                    a = list{k};
                    if isfield(a, 'name') && (~isfield(a, 'authtype') || strcmpi(a.authtype, 'Author'))
                        authors{end+1} = ndi.ontology.firstText(a.name); %#ok<AGROW>
                    end
                end
            end
            year = '';
            if isfield(rec, 'pubdate')
                y = regexp(ndi.ontology.firstText(rec.pubdate), '\d{4}', 'match', 'once');
                if ~isempty(y), year = y; end
            end
            venue = '';
            if isfield(rec, 'source')
                venue = ndi.ontology.firstText(rec.source);
            end
            definition = ndi.ontology.shortCitation(authors, year, venue);
            synonyms = {};
            if isfield(rec, 'articleids')
                ids = ndi.ontology.structList(rec.articleids);
                for k = 1:numel(ids)
                    if ~isfield(ids{k}, 'idtype') || ~isfield(ids{k}, 'value'), continue; end
                    v = ndi.ontology.firstText(ids{k}.value);
                    switch lower(ndi.ontology.firstText(ids{k}.idtype))
                        case 'doi',   s = ['doi:' v];
                        case 'pmid',  s = ['PMID:' v];
                        case {'pmc', 'pmcid'}
                            % db=pmc writes 'PMC3159421'; db=pubmed writes
                            % pmc 'PMC3159421' and pmcid 'pmc-id: PMC3159421;...'
                            s = regexp(v, 'PMC\d+', 'match', 'once');
                            if isempty(s) && ~isempty(regexp(v, '^\d+$', 'once')), s = ['PMC' v]; end
                            if ~isempty(s), s = ['PMCID:' s]; end
                        otherwise,    s = '';
                    end
                    if ~isempty(v) && ~isempty(s) && ~strcmpi(s, id) && ~any(strcmpi(synonyms, s))
                        synonyms{end+1} = s; %#ok<AGROW>
                    end
                end
            end
        end
    end % methods (Static)
end % classdef PubMed
