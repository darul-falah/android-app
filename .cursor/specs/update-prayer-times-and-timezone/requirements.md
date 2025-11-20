# Requirements Document

## Introduction

This document outlines the requirements for updating the prayer times in the Flutter prayer app and setting the timezone to India Standard Time (IST). The new prayer times are based on the provided image.

## Requirements

### Requirement 1: Update Prayer Times

**User Story:** As a user, I want to see the correct prayer times in the app, so that I can pray on time.

#### Acceptance Criteria
This section should have EARS requirements

1.  WHEN the app displays prayer times, THEN the system SHALL show Fajr at 05:20.
2.  WHEN the app displays prayer times, THEN the system SHALL show Zuhar at 12:50.
3.  WHEN the app displays prayer times, THEN the system SHALL show Asr at 17:10.
4.  WHEN the app displays prayer times, THEN the system SHALL show Magrib at 18:47.
5.  WHEN the app displays prayer times, THEN the system SHALL show Isha at 20:30.

### Requirement 2: Set Timezone to India Standard Time (IST)

**User Story:** As a user in India, I want the app to always use the Indian time zone, so that the prayer times are accurate for my location regardless of my device's timezone settings.

#### Acceptance Criteria

1.  WHEN the app calculates or displays any time-related information, THEN the system SHALL use India Standard Time (IST, UTC+5:30).
2.  IF the user's device is in a different timezone, THEN the system SHALL still display prayer times based on IST.

### Requirement 3: Dynamic Sunrise Time

**User Story:** As a user, I want the sunrise time to be automatically updated daily for Mumbai, so that it is always accurate.

#### Acceptance Criteria

1.  WHEN the app starts, THEN the system SHALL fetch the sunrise time for Mumbai for the current date.
2.  IF the app is unable to fetch the sunrise time, THEN the system SHALL use a default fallback time of 06:26.
3.  WHEN displaying prayer times, THEN the system SHALL show the fetched sunrise time.
