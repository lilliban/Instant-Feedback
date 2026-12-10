package ch.instantfeedback.companies;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.util.UUID;

@Entity
@Table(name = "feedback_questions")
public class FeedbackQuestion {

    @Id
    private UUID id;
    private String category;
    private int position;
    private String text;
    @Column(name = "text_de")
    private String textDe;
    @Column(name = "is_active")
    private boolean active;

    protected FeedbackQuestion() {
    }

    public UUID getId() { return id; }
    public String getText() { return text; }
    public String getTextDe() { return textDe; }
}
