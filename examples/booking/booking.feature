# What a person agrees to. A program is only accepted when it does the same. What the
# sentences mean to the program is in booking.words.
Feature: One slot, two users

  @start
  Scenario: In the beginning
    Given everybody is away
    And the slot is free

  @act
  Scenario: Hold the slot
    Given the slot is free
    And somebody is away
    When that user holds
    Then that user is holding
    And the slot is gone

  @act
  Scenario: Hold and do not pay
    Given somebody is holding
    When that user gives up
    Then that user is away
    And the slot is free

  @act
  Scenario: Pay
    Given somebody is holding
    When that user pays
    Then that user has paid

  @act
  Scenario: Nobody holds what is gone
    Given no other rule applies
    When somebody holds
    Then nothing changes

  @act
  Scenario: Only a hold can end, a paid slot stays
    Given no other rule applies
    When somebody gives up
    Then nothing changes

  @act
  Scenario: Nobody pays without a hold
    Given no other rule applies
    When somebody pays
    Then nothing changes

  @always
  Scenario: The slot is sold once
    Then at most 1 user has paid

  @always
  Scenario: A free slot has no holder
    Given the slot is free
    Then nobody is holding
    And nobody has paid

  Scenario: Who comes second waits
    Given Ann holds
    When Bob holds
    Then Ann is holding
    And Bob is away
    And the slot is gone

  Scenario: A payment without a hold does nothing
    Given Ann holds
    When Bob pays
    And Ann pays
    Then Ann has paid
    And Bob is away

  Scenario: A hold that ends frees the slot
    Given Ann holds
    When Ann gives up
    And Bob holds
    Then Bob is holding
    And at most 1 user is holding
