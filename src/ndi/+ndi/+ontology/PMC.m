% Location: +ndi/+ontology/PMC.m
classdef PMC < ndi.ontology
% PMC - NDI Ontology object for PubMed Central articles, written
% 'PMCID:PMC<n>' (also 'pmc:PMC<n>'), e.g. 'PMCID:PMC3159421'.
%   Inherits from ndi.ontology and implements lookupTermOrID for PMCIDs.
%
%   The record is read from NCBI E-utilities esummary (db=pmc,
%   retmode=json), which takes the PMCID's digits. The NAME is the article
%   title; the DEFINITION is a short citation (authors, year, journal),
%   never the abstract (Jess Haley, 2026-12-26; ndi-ontology-matlab#23).
%   The article's other identifiers (doi, PMID) are returned as SYNONYMS.
%   Lookup is by PMCID only.
%
%   Usage example:
%       [id, name, ~, def] = ndi.ontology.lookup('PMCID:PMC3159421');
%       % id = 'PMCID:PMC3159421'
%       % def = 'Maloney C (2011). Balisage Ser Markup Technol.'
%
%   See also: ndi.ontology.PubMed

    methods
        function obj = PMC()
            % PMC - Constructor for the PubMed Central lookup object.
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up a PMCID ('PMC3159421' or '3159421').
            arguments
                obj (1,1) ndi.ontology.PMC %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end
            uid = ndi.ontology.PMC.digits(term_or_id_or_name);
            body = ndi.ontology.PubMed.esummary('pmc', uid, 'PMC');
            [id, name, definition, synonyms] = ndi.ontology.PubMed.parseSummary(body, uid, 'PMCID', 'PMC');
        end % function lookupTermOrID
    end % methods

    methods (Static)
        function uid = digits(value)
            % DIGITS - The digits of a PMCID ('PMC3159421' -> '3159421').
            %   Raises ndi:ontology:PMC:InvalidID if VALUE is not a PMCID.
            v = regexprep(strtrim(char(value)), '^(PMCID|pmc):\s*', '', 'ignorecase');
            tok = regexp(v, '^(?:PMC)?(\d+)(?:\.\d+)?$', 'tokens', 'once', 'ignorecase');
            if isempty(tok)
                error('ndi:ontology:PMC:InvalidID', ...
                    '"%s" is not a PMCID (PMC<digits>); PMC is looked up by PMCID, not by title.', v);
            end
            uid = tok{1};
        end
    end % methods (Static)
end % classdef PMC
