//
//  ReadMe.md
//  MoviesList
//
# Movie Watchlist

A small iOS application for discovering movies, viewing movie details and managing a personal watchlist.

The project demonstrates the process of translating **user needs into requirements, acceptance criteria and a working product**, while also showing the technical understanding needed to work effectively with engineering teams.

## Product Goal

The goal is to provide users with a simple way to:

* Discover movies
* Understand basic movie information
* Save interesting movies for later
* Manage their personal watchlist
* Access previously loaded content when offline

## User Needs

The main user needs identified for the product are:

**Discover**
Users need an easy way to browse available movies.

**Evaluate**
Users need enough information about a movie to decide whether they are interested in it.

**Save**
Users need to keep track of movies they want to watch later.

**Access**
Previously discovered movies should remain accessible when connectivity is unavailable.

## Functional Requirements

| ID    | Requirement                                               | Priority |
| ----- | --------------------------------------------------------- | -------- |
| FR-01 | Users can browse available movies                         | Must     |
| FR-02 | Users can open movie details                              | Must     |
| FR-03 | Users can add a movie to the watchlist                    | Must     |
| FR-04 | Users can remove a movie from the watchlist               | Must     |
| FR-05 | Users can view their saved movies separately              | Must     |
| FR-06 | Watchlist state remains synchronized across screens       | Must     |
| FR-07 | Previously loaded movies can be accessed offline          | Should   |
| FR-08 | The application avoids unnecessary repeated data requests | Should   |

## User Stories

### Movie Discovery

> As a user, I want to browse available movies so that I can discover something I might want to watch.

### Movie Evaluation

> As a user, I want to view movie details so that I can decide whether I am interested in the movie.

### Watchlist Management

> As a user, I want to save and remove movies from my watchlist so that I can manage movies I want to watch later.

### Offline Access

> As a user, I want previously loaded movies to remain available offline so that I can access them without an internet connection.

## User Flow

```text id="j8k1k2"
Browse Movies
     ↓
Select Movie
     ↓
View Details
     ↓
Add to Watchlist
     ↓
Watchlist
     ↓
Open / Remove Movie
```

The same movie details flow can be accessed from both the **Movies** and **Watchlist** sections.

## Acceptance Criteria

### Add Movie

**Given** a movie is not in the watchlist
**When** the user selects the watchlist action
**Then** the movie is added to the watchlist
**And** the updated state is visible wherever the watchlist is displayed.

### Remove Movie

**Given** a movie is in the watchlist
**When** the user removes it
**Then** the movie is removed from the watchlist
**And** the updated state is reflected across relevant screens.

### Offline Access

**Given** movie data has previously been loaded
**When** the user has no network connection
**Then** previously cached movie data is displayed when available.

## Edge Cases

During the analysis, the following scenarios need to be considered:

* Network request fails
* User has no internet connection
* API returns no movies
* Movie image is unavailable
* User attempts to add an already saved movie
* Cached data is available but outdated
* Watchlist state changes while another screen is displaying the same movie

The expected behaviour should be defined for each scenario before implementation.

## Product → Engineering Traceability

The project follows a simple traceability approach:

```text id="q6l9k2"
User Need
    ↓
Requirement
    ↓
User Story
    ↓
Acceptance Criteria
    ↓
Implementation
    ↓
Validation
```

For example:

**User need:** Save a movie for later.

**Requirement:** The user can add and remove movies from the watchlist.

**Acceptance criteria:** Adding a movie updates the shared watchlist state and makes the movie visible in the Watchlist.

**Implementation:** A shared `WatchlistStore` is used as the source of truth.

**Validation:** Watchlist behaviour is covered by unit tests.

## Key Product Decisions

### Shared Watchlist State

The watchlist is treated as a shared source of truth rather than independent state maintained by individual screens.

**Reason:**
The same movie can be accessed from different parts of the application, so changes should be reflected consistently across the product.

### Offline Data

Previously loaded movie data is cached locally.

**Reason:**
The user should still be able to access content they have already discovered when connectivity is unavailable.

### Efficient Network Usage

Downloaded images are cached and previously loaded data is reused where appropriate.

**Reason:**
This reduces unnecessary network requests and improves the user experience.

## Technical Overview

The application is implemented using:

* SwiftUI for screens
* UIKit for navigation
* MVVM for presentation/state separation
* Coordinator pattern for navigation
* Combine and URLSession for networking
* Local caching for offline support
* Unit tests for important logic

The technical structure supports the product requirements while keeping responsibilities separated and testable.
