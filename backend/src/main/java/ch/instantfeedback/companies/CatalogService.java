package ch.instantfeedback.companies;

import org.springframework.stereotype.Service;

import java.util.List;

/** Categories and question sets. */
@Service
public class CatalogService {

    private final CategoryRepository categories;
    private final FeedbackQuestionRepository questions;

    public CatalogService(CategoryRepository categories, FeedbackQuestionRepository questions) {
        this.categories = categories;
        this.questions = questions;
    }

    public List<CategoryResponse> categories() {
        return categories(null);
    }

    /** Names in the language of the Accept-Language header; English if unknown. */
    public List<CategoryResponse> categories(String language) {
        boolean german = isGerman(language);
        return categories.findAll().stream()
                .map(c -> new CategoryResponse(c.getCode(),
                        german && c.getNameDe() != null ? c.getNameDe() : c.getName()))
                .sorted(java.util.Comparator.comparing(CategoryResponse::name))
                .toList();
    }

    /** The question set of the category, or the standard set if it has none. */
    public List<QuestionResponse> questionsFor(String category) {
        return questionsFor(category, null);
    }

    public List<QuestionResponse> questionsFor(String category, String language) {
        boolean german = isGerman(language);
        var set = questions.findByActiveTrueAndCategoryOrderByPosition(category);
        if (set.isEmpty()) {
            set = questions.findByActiveTrueAndCategoryIsNullOrderByPosition();
        }
        return set.stream()
                .map(q -> new QuestionResponse(q.getId(),
                        german && q.getTextDe() != null ? q.getTextDe() : q.getText()))
                .toList();
    }

    /** True when the Accept-Language header asks for German first, e.g. "de-CH,de;q=0.9". */
    static boolean isGerman(String acceptLanguage) {
        return acceptLanguage != null && acceptLanguage.trim().toLowerCase().startsWith("de");
    }
}
