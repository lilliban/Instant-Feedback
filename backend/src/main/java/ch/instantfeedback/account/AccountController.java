package ch.instantfeedback.account;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/account")
public class AccountController {

    public record RegisterRequest(@NotBlank @Email @Size(max = 200) String email,
                                  @NotBlank @Size(max = 100) String displayName,
                                  @NotBlank @Size(min = 8, max = 100) String password) {
    }

    public record LoginRequest(@NotBlank @Size(max = 200) String email,
                               @NotBlank @Size(max = 100) String password) {
    }

    public record RefreshRequest(@NotBlank @Size(max = 100) String refreshToken) {
    }

    public record LogoutRequest(@Size(max = 100) String refreshToken) {
    }

    public record Preferences(boolean showName) {
    }

    private final AccountService service;

    public AccountController(AccountService service) {
        this.service = service;
    }

    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public AccountService.Tokens register(@Valid @RequestBody RegisterRequest r) {
        return service.register(r.email(), r.displayName(), r.password());
    }

    @PostMapping("/login")
    public AccountService.Tokens login(@Valid @RequestBody LoginRequest r) {
        return service.login(r.email(), r.password());
    }

    @PostMapping("/refresh")
    public AccountService.Tokens refresh(@Valid @RequestBody RefreshRequest r) {
        return service.refresh(r.refreshToken());
    }

    @PutMapping("/preferences")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void preferences(@RequestHeader(value = "Authorization", required = false) String authorization,
                            @RequestBody Preferences preferences) {
        service.setShowName(service.requireUser(authorization), preferences.showName());
    }

    /** CONSUMER only: a user can delete only their own account. */
    @DeleteMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@RequestHeader(value = "Authorization", required = false) String authorization) {
        service.delete(service.requireUser(authorization));
    }

    @PostMapping("/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void logout(@RequestHeader(value = "Authorization", required = false) String authorization,
                       @Valid @RequestBody(required = false) LogoutRequest request) {
        service.logout(authorization, request == null ? null : request.refreshToken());
    }
}
