# SPDX-FileCopyrightText: 2022-2024 Jankari Tech Pvt. Ltd.
# SPDX-License-Identifier: AGPL-3.0-or-later
Feature: API endpoint for direct upload

  As an OpenProject user
  I want to upload files to Nextcloud from inside OpenProject
  So that I don't need to leave OpenProject, open Nextcloud and then search for the same work package to create a link.

  As an OpenProject admin
  I want the OpenProject front-end to send the files directly to Nextcloud
  So that the long requests for uploading don't block any resources on the OpenProject back-end.

  Background:
    Given user "Carol" has been created


  Scenario Outline: Send a file to the direct-upload endpoint
    Given user "Carol" got a direct-upload token for "/"
    When an anonymous user sends a multipart form data POST request to the "direct-upload/%last-created-direct-upload-token%" endpoint with:
      | file_name | "<valid-file-name>" |
      | data      | some data           |
    Then the HTTP status code should be "201"
    And the data of the response should match
    """"
    {
    "type": "object",
    "required": [
        "file_name",
        "file_id"
      ],
      "properties": {
          "file_name": {"type": "string", "pattern": "^<pattern>$"},
          "file_id": {"type" : "integer"}
      }
    }
    """
    And the content of file at "<file-name>" for user "Carol" should be "some data"
    Examples:
      | valid-file-name     | file-name       | pattern                           |
      | textfile0.txt       | textfile0.txt   | textfile0\\\.txt                  |
      | असजिलो file         | असजिलो file     | असजिलो file                       |
      | ?&$%?§ file.txt     | ?&$%?§ file.txt | \\\?\\\&\\\$\\\%\\\?§ file\\\.txt |
      | ../textfile.txt     | textfile.txt    | textfile\\\.txt                   |
      | folder/testfile.txt | testfile.txt    | testfile\\\.txt                   |
      | text\file.txt       | file.txt        | file\\\.txt                       |


  Scenario: Send an invalid filename to the direct-upload endpoint
    Given user "Carol" got a direct-upload token for "/"
    When an anonymous user sends a multipart form data POST request to the "direct-upload/%last-created-direct-upload-token%" endpoint with:
      | file_name | "         " |
      | data      | some data   |
    Then the HTTP status code should be "400"
    And the data of the response should match
    """"
    {
    "type": "object",
    "required": [
        "error"
      ],
      "properties": {
          "error": {"type": "string", "pattern": "^invalid file name$"}
      }
    }
    """

  Scenario: Send an empty filename to the direct-upload endpoint or exceed max_post_size
    # we cannot distinguish both cases
    Given user "Carol" got a direct-upload token for "/"
    When an anonymous user sends a multipart form data POST request to the "direct-upload/%last-created-direct-upload-token%" endpoint with:
      | file_name | ""          |
      | data      | some data   |
    Then the HTTP status code should be "413"
    And the data of the response should match
    """"
    {
    "type": "object",
    "required": [
        "error",
        "upload_limit"
      ],
      "properties": {
          "error": {"type": "string", "pattern": "^File was not uploaded\\. post_max_size exceeded\\?$"},
          "upload_limit": {"type": "integer"}
      }
    }
    """