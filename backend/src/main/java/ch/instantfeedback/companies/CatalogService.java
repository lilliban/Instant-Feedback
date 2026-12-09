package ch.instantfeedback.companies;

import org.springframework.data.domain.Sort;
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
        return categories.findAll(Sort.by("name")).stream()
                .map(c -> new CategoryResponse(c.getCode(), c.getName()))
                .toList();
    }

    /** The question set of the category, or the standard set if it has none. */
    public List<QuestionResponse> questionsFor(String category) {
        var set = questions.findByActiveTrueAndCategoryOrderByPosition(category);
        if (set.isEmpty()) {
            set = questions.findByActiveTrueAndCategoryIsNullOrderByPosition();
        }
        return set.stream()
                .map(q -> new QuestionResponse(q.getId(), q.getText()))
                .toList();
    }
}
