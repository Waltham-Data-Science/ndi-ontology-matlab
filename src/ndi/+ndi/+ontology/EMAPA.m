% Location: +ndi/+ontology/EMAPA.m
classdef EMAPA < ndi.ontology
% EMAPA - NDI Ontology object for the Mouse Developmental Anatomy Ontology (EMAPA, the abstract
% mouse anatomy, all stages together), such as brain (EMAPA:16894). Terms are
% OBO PURLs (http://purl.obolibrary.org/obo/EMAPA_<ID>), IDs are digits.
%   Inherits from ndi.ontology and implements lookupTermOrID for EMAPA.
%
%   See also: http://obofoundry.org/ontology/emapa.html
%             https://www.ebi.ac.uk/ols4/ontologies/emapa
%             https://bioregistry.io/registry/emapa

    methods
        function obj = EMAPA()
            % EMAPA - Constructor for the EMAPA ontology object.
            % Implicitly calls the superclass constructor ndi.ontology().
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up a term in the Mouse Developmental Anatomy Ontology (EMAPA) by ID or name.
            %
            %   [ID, NAME, DEFINITION, SYNONYMS] = lookupTermOrID(OBJ, TERM_OR_ID_OR_NAME)
            %
            %   Overrides the base class method to provide specific lookup
            %   functionality for the EMAPA ontology using the EBI OLS API via
            %   static helper methods from the ndi.ontology base class.
            %
            %   The input TERM_OR_ID_OR_NAME is the part of the original lookup string
            %   after the 'EMAPA:' prefix has been removed (e.g., '16894' or 'brain').
            %
            %   Example Usage (via dispatcher):
            %   [id, name] = ndi.ontology.lookup('EMAPA:16894'); % brain
            %   [id, name] = ndi.ontology.lookup('EMAPA:brain');
            %
            %   See also: ndi.ontology.lookup (static dispatcher),
            %             ndi.ontology.preprocessLookupInput (static helper),
            %             ndi.ontology.searchOLSAndPerformIRILookup (static helper)
            arguments
                obj (1,1) ndi.ontology.EMAPA %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end

            % Define ontology specifics for EMAPA
            ontology_prefix = 'EMAPA';
            ontology_name_ols = 'emapa';

            % --- Step 1: Preprocess Input using Base Class Static Helper ---
            % Determines if input is ID or name, prepares OLS query parameters.
            try
                % Call static method using full class name qualification
                [search_query, search_field, lookup_type_msg, ~] = ...
                    ndi.ontology.preprocessLookupInput(term_or_id_or_name, ontology_prefix);
            catch ME
                baseME = MException('ndi:ontology:EMAPA:PreprocessingError', ...
                     'Error preprocessing EMAPA lookup input "%s".', term_or_id_or_name);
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
                 baseME = MException('ndi:ontology:EMAPA:LookupFailed', ...
                     'EMAPA lookup failed for %s.', lookup_type_msg);
                 baseME = addCause(baseME, ME);
                 throw(baseME);
            end

        end % function lookupTermOrID

    end % methods

end % classdef EMAPA
