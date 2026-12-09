package ch.instantfeedback.companies;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.UUID;

public interface FeedbackQuestionRepository extends JpaRepository<FeedbackQuestion, UUID> {

    List<FeedbackQuestion> findByActiveTrueAndCategoryOrderByPosition(String category);

    List<FeedbackQuestion> findByActiveTrueAndCategoryIsNullOrderByPosition();
}
