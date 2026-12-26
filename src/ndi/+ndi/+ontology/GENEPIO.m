% Location: +ndi/+ontology/GENEPIO.m
classdef GENEPIO < ndi.ontology
% GENEPIO - NDI Ontology object for the Genomic Epidemiology Ontology (GENEPIO), such as genome
% annotation source (GENEPIO:0000096). Terms are OBO PURLs
% (http://purl.obolibrary.org/obo/GENEPIO_<ID>), IDs are seven digits.
%   Inherits from ndi.ontology and implements lookupTermOrID for GENEPIO.
%
%   See also: http://obofoundry.org/ontology/genepio.html
%             https://www.ebi.ac.uk/ols4/ontologies/genepio
%             https://bioregistry.io/registry/genepio

    methods
        function obj = GENEPIO()
            % GENEPIO - Constructor for the GENEPIO ontology object.
            % Implicitly calls the superclass constructor ndi.ontology().
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up a term in the Genomic Epidemiology Ontology (GENEPIO) by ID or name.
            %
            %   [ID, NAME, DEFINITION, SYNONYMS] = lookupTermOrID(OBJ, TERM_OR_ID_OR_NAME)
            %
            %   Overrides the base class method to provide specific lookup
            %   functionality for the GENEPIO ontology using the EBI OLS API via
            %   static helper methods from the ndi.ontology base class.
            %
            %   The input TERM_OR_ID_OR_NAME is the part of the original lookup string
            %   after the 'GENEPIO:' prefix has been removed (e.g., '0000096' or 'genome annotation source').
            %
            %   Example Usage (via dispatcher):
            %   [id, name] = ndi.ontology.lookup('GENEPIO:0000096'); % genome annotation source
            %   [id, name] = ndi.ontology.lookup('GENEPIO:genome annotation source');
            %
            %   See also: ndi.ontology.lookup (static dispatcher),
            %             ndi.ontology.preprocessLookupInput (static helper),
            %             ndi.ontology.searchOLSAndPerformIRILookup (static helper)
            arguments
                obj (1,1) ndi.ontology.GENEPIO %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end

            % Define ontology specifics for GENEPIO
            ontology_prefix = 'GENEPIO';
            ontology_name_ols = 'genepio';

            % --- Step 1: Preprocess Input using Base Class Static Helper ---
            % Determines if input is ID or name, prepares OLS query parameters.
            try
                % Call static method using full class name qualification
                [search_query, search_field, lookup_type_msg, ~] = ...
                    ndi.ontology.preprocessLookupInput(term_or_id_or_name, ontology_prefix);
            catch ME
                baseME = MException('ndi:ontology:GENEPIO:PreprocessingError', ...
                     'Error preprocessing GENEPIO lookup input "%s".', term_or_id_or_name);
                baseME = addCause(baseME, ME);
                throw(baseME);
            end

            % --- Step 2: Perform Search and IRI Lookup using Base Class Static Helper ---
            % Performs OLS search, verifies unique result, gets IRI, looks up IRI details.
            try
                % Call static method using full class name qualification
                [id, name, definition, synonyms] = ...
                    ndi.ontology.searchOLSAndPerformIRILookup(...
                        search_query, search_field, ontology_name_ols, ontology_prefix, lookup_type_msg);
            catch ME
                 baseME = MException('ndi:ontology:GENEPIO:LookupFailed', ...
                     'GENEPIO lookup failed for %s.', lookup_type_msg);
                 baseME = addCause(baseME, ME);
                 throw(baseME);
            end

        end % function lookupTermOrID

    end % methods

end % classdef GENEPIO
