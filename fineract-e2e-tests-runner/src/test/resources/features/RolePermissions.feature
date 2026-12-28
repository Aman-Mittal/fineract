@RolePermissionsFeature
Feature: Role permissions

  Scenario: A user can only grant permissions that the user holds
    When Admin creates a role named "INPUT_VALIDATION_TARGET_ROLE"
    When Admin creates new user with "INPUT_VALIDATION_ROLE_EDITOR" username, "INPUT_VALIDATION_ROLE_EDITOR_ROLE" role name and given permissions:
      | READ_ROLE        |
      | UPDATE_ROLE      |
      | PERMISSIONS_ROLE |
    Then Created user can grant permission "READ_ROLE" to the last created role
    Then Created user cannot grant permission "ALL_FUNCTIONS" to the last created role
    Then Created user cannot grant permission "CREATE_LOAN" to the last created role

  Scenario: The super user role can only be modified by a user holding all functions
    When Admin creates new user with "INPUT_VALIDATION_SUPER_ROLE" username, "INPUT_VALIDATION_SUPER_ROLE_ROLE" role name and given permissions:
      | READ_ROLE        |
      | UPDATE_ROLE      |
      | PERMISSIONS_ROLE |
    Then Created user cannot modify the permissions of the super user role
    Then Admin can modify the permissions of the super user role

  Scenario: With maker-checker enabled a role can only be assigned by a user who holds its permissions
    When Admin creates a role named "ROLE_ASSIGNMENT_TARGET_ROLE"
    When Admin grants permission "CREATE_LOAN" to the last created role
    When Admin creates new user with "ROLE_ASSIGNMENT_MAKER" username, "ROLE_ASSIGNMENT_MAKER_ROLE" role name and given permissions:
      | CREATE_USER |
      | CREATE_LOAN |
    When Created user is remembered as "maker"
    When Admin creates new user with "ROLE_ASSIGNMENT_LIMITED" username, "ROLE_ASSIGNMENT_LIMITED_ROLE" role name and given permissions:
      | CREATE_USER        |
      | CHECKER_SUPER_USER |
    When Created user is remembered as "limited checker super user"
    When Admin creates new user with "ROLE_ASSIGNMENT_CHECKER" username, "ROLE_ASSIGNMENT_CHECKER_ROLE" role name and given permissions:
      | CREATE_USER        |
      | CREATE_LOAN        |
      | CHECKER_SUPER_USER |
    When Created user is remembered as "checker super user"
    Given Global configuration "maker-checker" is enabled
    Given Maker-checker is enabled for permission "CREATE_USER"
# --- A maker is refused the role itself, and a request that carries a password is never queued ---
    Then "maker" cannot submit a user with the super user role
    Then "maker" cannot queue a user with the last created role for approval
# --- The request of a checker super user is not queued but runs at once, with the same role check ---
    Then "limited checker super user" cannot submit a user with the super user role
    Then "limited checker super user" cannot submit a user with the last created role
    Then "checker super user" cannot submit a user with the super user role
    Then "checker super user" can create a user with the last created role
    Given Maker-checker is disabled for permission "CREATE_USER"
    Given Global configuration "maker-checker" is disabled
