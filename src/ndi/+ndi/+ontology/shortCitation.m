function citation = shortCitation(authors, year, venue)
% SHORTCITATION - A short citation: authors, year and venue.
%
%   CITATION = ndi.ontology.shortCitation(AUTHORS, YEAR, VENUE)
%
%   The definition that the identifier lookups (doi, PMID, PMCID, ndicloud)
%   return for a publication or a dataset: who, when and where, never the
%   abstract (did-schema decision of Jess Haley, 2026-12-26, tracked in
%   Waltham-Data-Science/ndi-ontology-matlab#23).
%
%   AUTHORS is a cell array of author names as they are to be printed
%   ('Phale PS'); one or two are listed, three or more are written as the
%   first followed by 'et al.'. YEAR is a number or text ('' if unknown).
%   VENUE is the journal, repository or publisher ('' if unknown). Parts
%   that are empty are left out; if all are empty, CITATION is ''.
%
%   Example:
%       ndi.ontology.shortCitation({'Phale PS','Philippsen A','Kiefhaber T'}, 1998, 'Biochemistry')
%       % 'Phale PS et al. (1998). Biochemistry.'
    arguments
        authors = {}
        year = ''
        venue = ''
    end
    authors = cellstr(authors);
    authors = strtrim(authors(:)');
    authors = authors(~cellfun('isempty', authors));
    switch numel(authors)
        case 0
            who = '';
        case 1
            who = authors{1};
        case 2
            who = [authors{1} ' and ' authors{2}];
        otherwise
            who = [authors{1} ' et al.'];
    end
    if isnumeric(year)
        if isempty(year) || ~isfinite(year(1))
            year = '';
        else
            year = sprintf('%d', round(year(1)));
        end
    end
    year = strtrim(char(year));
    venue = strtrim(char(venue));

    citation = who;
    if ~isempty(year)
        citation = strtrim([citation ' (' year ').']);
    elseif ~isempty(citation) && ~endsWith(citation, '.')
        citation = [citation '.'];
    end
    if ~isempty(venue)
        if ~endsWith(venue, '.')
            venue = [venue '.'];
        end
        citation = strtrim([citation ' ' venue]);
    end
end
