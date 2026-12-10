package ch.instantfeedback.business;

import ch.instantfeedback.account.AccountService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

/** Company side. The role is checked on the server for every call. */
@RestController
@RequestMapping("/api/v1/business")
public class BusinessController {

    public record ClaimRequest(UUID companyId) {
    }

    private final BusinessService service;
    private final AccountService accounts;

    public BusinessController(BusinessService service, AccountService accounts) {
        this.service = service;
        this.accounts = accounts;
    }

    @PostMapping("/claim")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void claim(@RequestHeader(value = "Authorization", required = false) String authorization,
                      @RequestBody ClaimRequest request) {
        service.claim(accounts.requireUser(authorization), request.companyId());
    }

    @GetMapping("/dashboard")
    public BusinessService.Dashboard dashboard(
            @RequestHeader(value = "Authorization", required = false) String authorization) {
        return service.dashboard(accounts.requireUser(authorization));
    }
}
