classdef TestEMPTYSources < matlab.unittest.TestCase
    % TestEMPTYSources - Offline tests of the order in which EMPTY lookups
    %   read their OWL files: main, then the V2 branch (its released
    %   empty-base.owl, then its edit file), then development. empty-ontology
    %   PR #22 merges into V2 (Jess Haley, 2026-10-21), so a term minted for
    %   the NDI V2 work is on V2 before it is on main, and must still
    %   resolve. Until V2 merges to main, releases are built from V2, and
    %   V2's released file is read before its source file (Jess Haley,
    %   2026-12-21, [the ontology releases from V2 until V2 merges]).

    properties (Constant)
        MainBody = [ ...
            'Ontology(<http://purl.obolibrary.org/obo/empty.owl>' newline ...
            'AnnotationAssertion(rdfs:label obo:EMPTY_0000002 "Behavioral measurement"@en)' newline ...
            ')'];
        V2Body = [ ...
            'Ontology(<http://purl.obolibrary.org/obo/empty.owl>' newline ...
            'AnnotationAssertion(rdfs:label obo:EMPTY_0000002 "Behavioral measurement"@en)' newline ...
            '# Class: obo:EMPTY_0000359 (ethics jurisdiction)' newline ...
            'AnnotationAssertion(obo:IAO_0000115 obo:EMPTY_0000359 "The jurisdiction under which the ethics assessment was conducted.")' newline ...
            'AnnotationAssertion(rdfs:label obo:EMPTY_0000359 "ethics jurisdiction"@en)' newline ...
            ')'];
        % V2's released empty-base.owl (OWL/XML, as the ODK release writes
        % it): EMPTY_0000360 as released. V2's edit file (V2EditBody) holds
        % the same term with a later, unreleased label, and EMPTY_0000359,
        % which is not released yet.
        V2ReleasedBody = [ ...
            '<?xml version="1.0"?>' newline ...
            '<rdf:RDF xmlns:obo="http://purl.obolibrary.org/obo/" xmlns:owl="http://www.w3.org/2002/07/owl#" xmlns:rdfs="http://www.w3.org/2000/01/rdf-schema#">' newline ...
            '<owl:Class rdf:about="http://purl.obolibrary.org/obo/EMPTY_0000002">' newline ...
            '<rdfs:label xml:lang="en">Behavioral measurement</rdfs:label>' newline ...
            '</owl:Class>' newline ...
            '<owl:Class rdf:about="http://purl.obolibrary.org/obo/EMPTY_0000360">' newline ...
            '<obo:IAO_0000115>The released definition.</obo:IAO_0000115>' newline ...
            '<rdfs:label xml:lang="en">released label</rdfs:label>' newline ...
            '</owl:Class>' newline ...
            '</rdf:RDF>'];
        V2EditBody = [ ...
            'Ontology(<http://purl.obolibrary.org/obo/empty.owl>' newline ...
            'AnnotationAssertion(rdfs:label obo:EMPTY_0000002 "Behavioral measurement"@en)' newline ...
            '# Class: obo:EMPTY_0000359 (ethics jurisdiction)' newline ...
            'AnnotationAssertion(obo:IAO_0000115 obo:EMPTY_0000359 "The jurisdiction under which the ethics assessment was conducted.")' newline ...
            'AnnotationAssertion(rdfs:label obo:EMPTY_0000359 "ethics jurisdiction"@en)' newline ...
            '# Class: obo:EMPTY_0000360 (edited label)' newline ...
            'AnnotationAssertion(obo:IAO_0000115 obo:EMPTY_0000360 "The edited definition.")' newline ...
            'AnnotationAssertion(rdfs:label obo:EMPTY_0000360 "edited label"@en)' newline ...
            ')'];
    end

    methods (Test)

        function testTheV2BranchIsASource(testCase)
            urls = ndi.ontology.EMPTY.sourceUrls();
            testCase.verifyEqual(urls{1}, ndi.ontology.EMPTY.OWL_URL_MAIN, 'main is read first');
            testCase.verifyTrue(any(contains(urls, '/empty-ontology/V2/src/ontology/empty-edit.owl')));
            testCase.verifyTrue(any(contains(urls, '/empty-ontology/V2/empty-base.owl')));
            testCase.verifyTrue(any(contains(urls, '/empty-ontology/development/')));
        end

        function testV2ReleasedIsReadBeforeV2Edit(testCase)
            urls = ndi.ontology.EMPTY.sourceUrls();
            testCase.verifyEqual(urls, { ...
                'https://raw.githubusercontent.com/Waltham-Data-Science/empty-ontology/main/empty-base.owl', ...
                'https://raw.githubusercontent.com/Waltham-Data-Science/empty-ontology/V2/empty-base.owl', ...
                'https://raw.githubusercontent.com/Waltham-Data-Science/empty-ontology/V2/src/ontology/empty-edit.owl', ...
                'https://raw.githubusercontent.com/Waltham-Data-Science/empty-ontology/development/src/ontology/empty-edit.owl'}, ...
                'main, then V2 released, then V2 edit, then development');
        end

        function testAReleasedV2TermAnswersFromTheRelease(testCase)
            % A term in both V2 files resolves from the released file, by ID
            % and by its released label.
            [id, name, definition] = ndi.ontology.EMPTY().lookupFromSources( ...
                ndi.ontology.EMPTY.sourceUrls(), '0000360', @(u) testCase.serveReleased(u));
            testCase.verifyEqual(id, 'EMPTY:0000360');
            testCase.verifyEqual(name, 'released label');
            testCase.verifyEqual(definition, 'The released definition.');
            [id, name] = ndi.ontology.EMPTY().lookupFromSources( ...
                ndi.ontology.EMPTY.sourceUrls(), 'released label', @(u) testCase.serveReleased(u));
            testCase.verifyEqual(id, 'EMPTY:0000360');
            testCase.verifyEqual(name, 'released label');
        end

        function testAnUnreleasedV2TermFallsBackToTheEditFile(testCase)
            % A term accepted on V2 but not yet released still resolves.
            [id, name, definition] = ndi.ontology.EMPTY().lookupFromSources( ...
                ndi.ontology.EMPTY.sourceUrls(), '0000359', @(u) testCase.serveReleased(u));
            testCase.verifyEqual(id, 'EMPTY:0000359');
            testCase.verifyEqual(name, 'ethics jurisdiction');
            testCase.verifyEqual(definition, ...
                'The jurisdiction under which the ethics assessment was conducted.');
            [id, name] = ndi.ontology.EMPTY().lookupFromSources( ...
                ndi.ontology.EMPTY.sourceUrls(), 'ethics jurisdiction', @(u) testCase.serveReleased(u));
            testCase.verifyEqual(id, 'EMPTY:0000359');
            testCase.verifyEqual(name, 'ethics jurisdiction');
        end

        function testAMissingV2ReleaseFallsBackToTheEditFile(testCase)
            % V2's released file absent (HTTP 404): the edit file answers.
            [id, name] = ndi.ontology.EMPTY().lookupFromSources( ...
                ndi.ontology.EMPTY.sourceUrls(), '0000360', @(u) testCase.serveNoV2Release(u));
            testCase.verifyEqual(id, 'EMPTY:0000360');
            testCase.verifyEqual(name, 'edited label');
        end

        function testAV2OnlyTermResolves(testCase)
            [id, name, definition] = ndi.ontology.EMPTY().lookupFromSources( ...
                ndi.ontology.EMPTY.sourceUrls(), '0000359', @(u) testCase.serve(u));
            testCase.verifyEqual(id, 'EMPTY:0000359');
            testCase.verifyEqual(name, 'ethics jurisdiction');
            testCase.verifyEqual(definition, ...
                'The jurisdiction under which the ethics assessment was conducted.');
            [id, name] = ndi.ontology.EMPTY().lookupFromSources( ...
                ndi.ontology.EMPTY.sourceUrls(), 'ethics jurisdiction', @(u) testCase.serve(u));
            testCase.verifyEqual(id, 'EMPTY:0000359');
            testCase.verifyEqual(name, 'ethics jurisdiction');
        end

        function testMainAnswersFirst(testCase)
            [id, name] = ndi.ontology.EMPTY().lookupFromSources( ...
                ndi.ontology.EMPTY.sourceUrls(), '0000002', @(u) testCase.serve(u));
            testCase.verifyEqual(id, 'EMPTY:0000002');
            testCase.verifyEqual(name, 'Behavioral measurement');
        end

        function testATermNowhereFails(testCase)
            testCase.verifyError(@() ndi.ontology.EMPTY().lookupFromSources( ...
                ndi.ontology.EMPTY.sourceUrls(), '9999999', @(u) testCase.serve(u)), ...
                'ndi:ontology:EMPTY:LookupFailed');
        end

    end % methods (Test)

    methods
        function body = serve(testCase, url)
            % main and both V2 files exist; development does not (404)
            if contains(url, '/main/')
                body = testCase.MainBody;
            elseif contains(url, '/V2/')
                body = testCase.V2Body;
            else
                error('test:http', 'The server returned the status 404 with message "Not Found".');
            end
        end

        function body = serveReleased(testCase, url)
            % main, V2's released file and V2's edit file exist, each
            % different; development does not (404)
            switch url
                case ndi.ontology.EMPTY.OWL_URL_MAIN
                    body = testCase.MainBody;
                case ndi.ontology.EMPTY.OWL_URL_V2
                    body = testCase.V2ReleasedBody;
                case ndi.ontology.EMPTY.OWL_URL_V2_EDIT
                    body = testCase.V2EditBody;
                otherwise
                    error('test:http', 'The server returned the status 404 with message "Not Found".');
            end
        end

        function body = serveNoV2Release(testCase, url)
            % as serveReleased, but V2's released file is missing (404)
            if strcmp(url, ndi.ontology.EMPTY.OWL_URL_V2)
                error('test:http', 'The server returned the status 404 with message "Not Found".');
            end
            body = testCase.serveReleased(url);
        end
    end

end % classdef
