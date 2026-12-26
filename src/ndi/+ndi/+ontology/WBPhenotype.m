% Location: +ndi/+ontology/WBPhenotype.m
classdef WBPhenotype < ndi.ontology
% WBPhenotype - NDI Ontology object for the C. elegans Phenotype Ontology (WBPhenotype), such as
% locomotion variant (WBPhenotype:0000643). Terms are OBO PURLs
% (http://purl.obolibrary.org/obo/WBPhenotype_<ID>), IDs are seven digits.
%   Inherits from ndi.ontology and implements lookupTermOrID for WBPhenotype.
%
%   See also: http://obofoundry.org/ontology/wbphenotype.html
%             https://www.ebi.ac.uk/ols4/ontologies/wbphenotype
%             https://bioregistry.io/registry/wbphenotype

    methods
        function obj = WBPhenotype()
            % WBPhenotype - Constructor for the WBPhenotype ontology object.
            % Implicitly calls the superclass constructor ndi.ontology().
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up a term in the C. elegans Phenotype Ontology (WBPhenotype) by ID or name.
            %
            %   [ID, NAME, DEFINITION, SYNONYMS] = lookupTermOrID(OBJ, TERM_OR_ID_OR_NAME)
            %
            %   Overrides the base class method to provide specific lookup
            %   functionality for the WBPhenotype ontology using the EBI OLS API via
            %   static helper methods from the ndi.ontology base class.
            %
            %   The input TERM_OR_ID_OR_NAME is the part of the original lookup string
            %   after the 'WBPhenotype:' prefix has been removed (e.g., '0000643' or 'locomotion variant').
            %
            %   Example Usage (via dispatcher):
            %   [id, name] = ndi.ontology.lookup('WBPhenotype:0000643'); % locomotion variant
            %   [id, name] = ndi.ontology.lookup('WBPhenotype:locomotion variant');
            %
            %   See also: ndi.ontology.lookup (static dispatcher),
            %             ndi.ontology.preprocessLookupInput (static helper),
            %             ndi.ontology.searchOLSAndPerformIRILookup (static helper)
            arguments
                obj (1,1) ndi.ontology.WBPhenotype %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end

            % Define ontology specifics for WBPhenotype
            ontology_prefix = 'WBPhenotype';
            ontology_name_ols = 'wbphenotype';

            % --- Step 1: Preprocess Input using Base Class Static Helper ---
            % Determines if input is ID or name, prepares OLS query parameters.
            try
                % Call static method using full class name qualification
                [search_query, search_field, lookup_type_msg, ~] = ...
                    ndi.ontology.preprocessLookupInput(term_or_id_or_name, ontology_prefix);
            catch ME
                baseME = MException('ndi:ontology:WBPhenotype:PreprocessingError', ...
                     'Error preprocessing WBPhenotype lookup input "%s".', term_or_id_or_name);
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
                 baseME = MException('ndi:ontology:WBPhenotype:LookupFailed', ...
                     'WBPhenotype lookup failed for %s.', lookup_type_msg);
                 baseME = addCause(baseME, ME);
                 throw(baseME);
            end

        end % function lookupTermOrID

    end % methods

end % classdef WBPhenotype
