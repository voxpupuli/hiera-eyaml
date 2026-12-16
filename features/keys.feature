Feature: eyaml key generation

  In order to encrypt data with various encryption methods
  As a developer using hiera-eyaml
  I want to use the eyaml tool to generate keys and certs

  Scenario: create some pkcs7 keys
    When I run `eyaml createkeys --pkcs7-public-key keys/new_public_key.pem --pkcs7-private-key keys/new_private_key.pem`
    Then the output should match /Keys created OK/
    When I run `openssl x509 -in keys/new_public_key.pem -noout -issuer`
    Then the output should contain "hiera-eyaml"

  Scenario: decline to overwrite some pkcs7 keys
    When I run `touch keys/new_private_key.pem`
    And I run `eyaml createkeys --pkcs7-public-key keys/new_public_key.pem --pkcs7-private-key keys/new_private_key.pem` interactively
    And I wait for stderr to contain "Are you sure you want to overwrite \"keys/new_private_key.pem\"? (y/N): "
    And I type ""
    Then the output should match /User aborted/

  Scenario: overwrite some pkcs7 keys
    When I run `touch keys/new_public_key.pem keys/new_private_key.pem`
    And I run `eyaml createkeys --pkcs7-public-key keys/new_public_key.pem --pkcs7-private-key keys/new_private_key.pem` interactively
    And I wait for stderr to contain "Are you sure you want to overwrite \"keys/new_private_key.pem\"? (y/N): "
    And I type "y"
    And I wait for stderr to contain "Are you sure you want to overwrite \"keys/new_public_key.pem\"? (y/N): "
    And I type "y"
    Then the output should match /Keys created OK/

  Scenario: create missing pkcs7 keys dir
    When I run `eyaml createkeys --pkcs7-public-key keys/missing/new_public_key.pem --pkcs7-private-key keys/missing/new_private_key.pem`
    Then the output should contain "Created key directory: keys/missing"

  Scenario: create some plaintext keys
    When I run `eyaml createkeys -n plaintext`
    Then the output should match /success/

  Scenario: createkeys does not run a command embedded in a key path
    Given a file named ".eyaml/config.yaml" with:
      """
      pkcs7_private_key: "|ruby -e \"File.write('pwned.txt','pwned')\""
      pkcs7_public_key: keys/new_public_key.pem
      """
    When I run `eyaml createkeys`
    Then the file named "pwned.txt" should not exist
