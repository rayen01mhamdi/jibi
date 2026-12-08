
package com.jibi.account;

import com.jibi.common.CurrentUser;
import com.jibi.user.User;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.Set;

@Service
public class AccountService {

    private static final Set<String> ALLOWED_TYPES =
            Set.of("CASH", "BANK", "E_WALLET", "SAVINGS");

    private final AccountRepository accountRepository;
    private final CurrentUser currentUser;

    public AccountService(
            AccountRepository accountRepository,
            CurrentUser currentUser
    ) {
        this.accountRepository = accountRepository;
        this.currentUser = currentUser;
    }

    @Transactional
    public Account createAccount(
            String name,
            String type,
            String currency,
            BigDecimal initialBalance
    ) {
        User user = currentUser.get();

        if (name == null || name.isBlank()) {
            throw new IllegalArgumentException("Account name is required.");
        }

        if (type == null || !ALLOWED_TYPES.contains(type.toUpperCase())) {
            throw new IllegalArgumentException("Invalid account type.");
        }

        if (currency == null || !currency.matches("[A-Za-z]{3}")) {
            throw new IllegalArgumentException("Invalid currency.");
        }

        if (initialBalance == null || initialBalance.compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalArgumentException("Initial balance cannot be negative.");
        }

        String accountName = name.trim();

        if (accountRepository.existsByNameAndUserId(accountName, user.getId())) {
            throw new IllegalArgumentException("Account name already exists.");
        }

        Account account = new Account();
        account.setUser(user);
        account.setName(accountName);
        account.setType(type.toUpperCase());
        account.setCurrency(currency.toUpperCase());
        account.setBalance(initialBalance);
        account.setAllowOverdraft(false);
        account.setActive(true);

        return accountRepository.save(account);
    }

    @Transactional(readOnly = true)
    public List<Account> getMyAccounts() {
        return accountRepository.findAllByUserIdAndActiveTrue(
                currentUser.getId()
        );
    }

    @Transactional(readOnly = true)
    public Account getMyAccount(Long accountId) {
        return accountRepository.findByIdAndUserId(
                accountId,
                currentUser.getId()
        ).orElseThrow(() ->
                new IllegalArgumentException("Account not found.")
        );
    }

@Transactional
public Account updateAccount(
        Long accountId,
        String name,
        String type,
        String currency
) {
    Account account = getMyAccount(accountId);

    if (name != null) {
        if (name.isBlank()) {
            throw new IllegalArgumentException("Account name cannot be empty.");
        }

        String newName = name.trim();

        if (!newName.equals(account.getName())
                && accountRepository.existsByNameAndUserId(
                        newName, currentUser.getId())) {
            throw new IllegalArgumentException("Account name already exists.");
        }

        account.setName(newName);
    }

    if (type != null) {
        String normalizedType = type.toUpperCase();

        if (!ALLOWED_TYPES.contains(normalizedType)) {
            throw new IllegalArgumentException("Invalid account type.");
        }

        account.setType(normalizedType);
    }

    if (currency != null) {
        if (!currency.matches("[A-Za-z]{3}")) {
            throw new IllegalArgumentException("Invalid currency.");
        }

        account.setCurrency(currency.toUpperCase());
    }

    return accountRepository.save(account);
}

@Transactional
public Account deactivateAccount(Long accountId) {
    Account account = getMyAccount(accountId);
    account.setActive(false);
    return accountRepository.save(account);
}

}
