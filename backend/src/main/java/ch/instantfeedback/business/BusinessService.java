package ch.instantfeedback.business;

import ch.instantfeedback.companies.CatalogService;
import ch.instantfeedback.companies.CompanyResponse;
import ch.instantfeedback.companies.CompanyService;
import ch.instantfeedback.feedback.FeedbackResponse;
import ch.instantfeedback.feedback.FeedbackService;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.UUID;

/**
 * Company dashboard. In the prototype the first account that claims a company
 * becomes its owner; checking that it really owns the company is not built.
 */
@Service
public class BusinessService {

    public record QuestionAverage(String question, Double average, int answers) {
    }

    public record Dashboard(CompanyResponse company, List<QuestionAverage> questions,
                            List<FeedbackResponse> feedbacks) {
    }

    private final BusinessMemberRepository members;
    private final CompanyService companies;
    private final CatalogService catalog;
    private final FeedbackService feedback;

    public BusinessService(BusinessMemberRepository members, CompanyService companies,
                           CatalogService catalog, FeedbackService feedback) {
        this.members = members;
        this.companies = companies;
        this.catalog = catalog;
        this.feedback = feedback;
    }

    @Transactional
    public void claim(UUID userId, UUID companyId) {
        companies.get(companyId);
        if (members.existsById(companyId) || members.findByUserId(userId).isPresent()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Company or account already linked");
        }
        members.save(new BusinessMember(companyId, userId));
    }

    @Transactional(readOnly = true)
    public Dashboard dashboard(UUID userId) {
        UUID companyId = members.findByUserId(userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.FORBIDDEN, "Not a company account"))
                .getCompanyId();
        var company = companies.get(companyId);
        var entries = feedback.listForCompany(companyId);
        var questions = catalog.questionsFor(company.category()).stream().map(q -> {
            var stars = feedback.answerStars(companyId, q.id());
            Double average = stars.isEmpty() ? null
                    : stars.stream().mapToInt(Short::intValue).average().orElse(0);
            return new QuestionAverage(q.text(), average, stars.size());
        }).toList();
        return new Dashboard(company, questions, entries);
    }
}
