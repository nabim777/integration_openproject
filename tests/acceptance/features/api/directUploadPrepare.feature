# SPDX-FileCopyrightText: 2022-2023 Jankari Tech Pvt. Ltd.
# SPDX-License-Identifier: AGPL-3.0-or-later
Feature: API endpoint to prepare direct upload

  As an OpenProject user
  I want to upload files to Nextcloud from inside OpenProject
  So that I don't need to leave OpenProject, open Nextcloud and then search for the same work package to create a link.

  As an OpenProject admin
  I want the OpenProject front-end to send the files directly to Nextcloud
  So that the long requests for uploading don't block any resources on the OpenProject back-end.

  Background:
    Given user "Carol" has been created

  Scenario Outline: Get a direct-upload token for a folder
    Given user "Carol" has created folder <folder>
    When user "Carol" sends a POST request to the direct-upload-token endpoint with the ID of <folder>
    Then the HTTP status code should be "200"
    And the data of the response should match
    """"
    {
    "type": "object",
    "required": [
        "token",
        "expires_on"
      ],
      "properties": {
          "token": {"type": "string", "pattern": "^[A-Za-z0-9]{64}$"},
          "expires_on" : {"type" : "integer", "minimum": %now+3500s%, "maximum": %now+3600s%}
      }
    }
    """
    Examples:
      | folder                |
      | "/forOpenProject"     |
      | "/folder with spaces" |
      | "/a/sub/folder"       |
      | "/असजिलो folder"      |
      | "/?&$%?§ folder"      |


  Scenario: Try to get a direct-upload token for the root folder
    When user "Carol" sends a POST request to the direct-upload-token endpoint with the ID of "/"
    Then the HTTP status code should be "200"
    And the data of the response should match
    """"
    {
    "type": "object",
    "required": [
        "token",
        "expires_on"
      ],
      "properties": {
          "token": {"type": "string", "pattern": "^[A-Za-z0-9]{64}$"},
          "expires_on" : {"type" : "integer", "minimum": %now+3500s%, "maximum": %now+3600s%}
      }
    }
    """