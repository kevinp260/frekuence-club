import assert from 'node:assert/strict';
import { test } from 'node:test';

import { eventRoute, HOMEPAGE_DECK_LIMIT, selectHomepageEvents } from '../../src/data/events.ts';

const now = new Date('2030-01-01T00:00:00Z');

function event(slug, { startsAt, endsAt, featured = false, status = 'scheduled' }) {
  return {
    slug,
    startsAt: startsAt ? new Date(startsAt) : null,
    endsAt: endsAt ? new Date(endsAt) : null,
    featured,
    status,
  };
}

test('featured valid upcoming event overrides the earliest upcoming event', () => {
  const earliest = event('earliest', {
    startsAt: '2030-02-01T22:00:00Z',
    endsAt: '2030-02-02T05:00:00Z',
  });
  const featured = event('featured', {
    startsAt: '2030-03-01T22:00:00Z',
    endsAt: '2030-03-02T05:00:00Z',
    featured: true,
  });

  const result = selectHomepageEvents([featured, earliest], now);

  assert.equal(result.primary, featured);
  assert.deepEqual(result.upcomingDeck, [earliest]);
  assert.deepEqual(result.pastDeck, []);
});

test('an in-progress event remains eligible as the homepage primary event', () => {
  const inProgress = event('in-progress', {
    startsAt: '2029-12-31T22:00:00Z',
    endsAt: '2030-01-01T02:00:00Z',
  });

  const result = selectHomepageEvents([inProgress], now);

  assert.equal(result.primary, inProgress);
  assert.equal(result.hasPublishedEvents, true);
  assert.deepEqual(result.upcomingDeck, []);
  assert.deepEqual(result.pastDeck, []);
});

test('cancelled and past featured events are ignored and earliest valid event wins', () => {
  const cancelledFeatured = event('cancelled-featured', {
    startsAt: '2030-01-05T22:00:00Z',
    endsAt: '2030-01-06T05:00:00Z',
    featured: true,
    status: 'cancelled',
  });
  const pastFeatured = event('past-featured', {
    startsAt: '2029-12-01T22:00:00Z',
    endsAt: '2029-12-02T05:00:00Z',
    featured: true,
  });
  const earliest = event('earliest', {
    startsAt: '2030-02-01T22:00:00Z',
    endsAt: '2030-02-02T05:00:00Z',
  });

  assert.equal(
    selectHomepageEvents([cancelledFeatured, pastFeatured, earliest], now).primary,
    earliest,
  );
});

test('secondary homepage deck is chronological and capped at five', () => {
  const events = Array.from({ length: 8 }, (_, index) =>
    event(`event-${index}`, {
      startsAt: `2030-${String(index + 2).padStart(2, '0')}-01T22:00:00Z`,
      endsAt: `2030-${String(index + 2).padStart(2, '0')}-02T05:00:00Z`,
    }),
  ).reverse();

  const result = selectHomepageEvents(events, now);

  assert.equal(result.primary.slug, 'event-0');
  assert.equal(result.upcomingDeck.length, HOMEPAGE_DECK_LIMIT);
  assert.deepEqual(
    result.upcomingDeck.map(({ slug }) => slug),
    ['event-1', 'event-2', 'event-3', 'event-4', 'event-5'],
  );
});

test('recent past events remain a separate deck', () => {
  const older = event('older', {
    startsAt: '2029-10-01T22:00:00Z',
    endsAt: '2029-10-02T05:00:00Z',
  });
  const recent = event('recent', {
    startsAt: '2029-12-01T22:00:00Z',
    endsAt: '2029-12-02T05:00:00Z',
  });

  const result = selectHomepageEvents([older, recent], now);

  assert.equal(result.primary, null);
  assert.equal(result.hasPublishedEvents, true);
  assert.deepEqual(result.upcomingDeck, []);
  assert.deepEqual(result.pastDeck, [recent, older]);
});

test('upcoming and past decks are returned together', () => {
  const current = event('current', {
    startsAt: '2029-12-31T22:00:00Z',
    endsAt: '2030-01-01T02:00:00Z',
  });
  const future = event('future', {
    startsAt: '2030-02-01T22:00:00Z',
    endsAt: '2030-02-02T05:00:00Z',
  });
  const past = event('past', {
    startsAt: '2029-12-01T22:00:00Z',
    endsAt: '2029-12-02T05:00:00Z',
  });

  const result = selectHomepageEvents([past, future, current], now);

  assert.equal(result.primary, current);
  assert.deepEqual(result.upcomingDeck, [future]);
  assert.deepEqual(result.pastDeck, [past]);
});

test('an undated published event remains an upcoming announcement', () => {
  const dated = event('dated', {
    startsAt: '2030-02-01T22:00:00Z',
    endsAt: '2030-02-02T05:00:00Z',
  });
  const undated = event('undated', { startsAt: null, endsAt: null });

  const result = selectHomepageEvents([undated, dated], now);

  assert.equal(result.primary, dated);
  assert.deepEqual(result.upcomingDeck, [undated]);
  assert.deepEqual(result.pastDeck, []);
});

test('empty fallback is returned only for an empty published API result', () => {
  const result = selectHomepageEvents([], now);

  assert.equal(result.primary, null);
  assert.equal(result.hasPublishedEvents, false);
  assert.deepEqual(result.upcomingDeck, []);
  assert.deepEqual(result.pastDeck, []);
});

test('localized event detail paths preserve the slug and trailing slash', () => {
  assert.equal(eventRoute('stable-signal', 'sq'), '/events/stable-signal/');
  assert.equal(eventRoute('stable-signal', 'en'), '/en/events/stable-signal/');
});
