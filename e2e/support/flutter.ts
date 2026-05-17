import { Page, expect } from '@playwright/test';

// Hash routes of the Flutter Web app (go_router uses the hash URL strategy).
export const ROUTES = {
  home: '/',
  apiStatus: '/status/api',
  connections: '/catalog/connections',
  credentials: '/catalog/credentials',
  fieldMappings: '/catalog/field-mappings',
  datasets: '/catalog/datasets',
  queryDefinitions: '/catalog/query-definitions',
  dashboardDefinitions: '/catalog/dashboard-definitions',
  reportDefinitions: '/catalog/report-definitions',
  executionRequests: '/runtime/execution-requests',
} as const;

export type RouteKey = keyof typeof ROUTES;

/** Navigates to a hash route and waits for the Flutter engine to attach. */
export async function openApp(page: Page, route = '/'): Promise<void> {
  await page.goto(`/#${route}`);
  await waitForFlutter(page);
}

/** Waits for the Flutter Web engine to attach its render surface. */
export async function waitForFlutter(page: Page): Promise<void> {
  await page.waitForSelector('flt-glass-pane, flutter-view', {
    state: 'attached',
    timeout: 30_000,
  });
}

/**
 * Enables the Flutter semantics tree. Flutter Web paints text on a <canvas>,
 * so rendered content is invisible to the DOM until accessibility is on.
 * Clicking the semantics placeholder makes Flutter mirror the UI into
 * <flt-semantics> nodes that Playwright can inspect.
 */
export async function enableSemantics(page: Page): Promise<void> {
  const placeholder = page.locator('flt-semantics-placeholder');
  await placeholder.waitFor({ state: 'attached', timeout: 30_000 });

  await placeholder.dispatchEvent('click');
  try {
    await page.waitForSelector('flt-semantics-host', {
      state: 'attached',
      timeout: 8_000,
    });
  } catch {
    // Fallback: a forced real click if the synthetic event was not enough.
    await placeholder.click({ force: true });
    await page.waitForSelector('flt-semantics-host', {
      state: 'attached',
      timeout: 12_000,
    });
  }

  // The semantics tree populates over the next post-enable frames. The shell
  // top bar exposes a stable, route-agnostic anchor ("Ambiente local"); the
  // sidebar is painted on canvas but not mirrored into the semantics tree.
  await expect
    .poll(() => accessibleText(page), { timeout: 20_000 })
    .toContain('Ambiente local');
}

/**
 * Clicks a node in the Flutter semantics tree whose accessible text (inner
 * text or aria-label) contains [text]. Flutter Web mirrors interactive widgets
 * into <flt-semantics> nodes, so this drives real buttons by their stable,
 * human-readable label rather than fragile canvas coordinates.
 *
 * It deliberately prefers an *interactive* node (`role="button"`, an anchor or
 * a focusable/tappable node) over a plain text container: clicking a non-
 * interactive ancestor that merely contains the label does not reach Flutter's
 * hit-test. When several interactive nodes match it picks the most specific
 * one (the fewest descendants), then falls back to any matching node.
 *
 * Returns true when a matching node was found and clicked.
 */
export async function clickSemanticByText(
  page: Page,
  text: string,
): Promise<boolean> {
  return page.evaluate((needle) => {
    const host = document.querySelector('flt-semantics-host');
    if (!host) {
      return false;
    }
    const lowered = needle.toLowerCase();
    const nodes = Array.from(host.querySelectorAll<HTMLElement>('*'));

    const matches = nodes.filter((node) => {
      const label = (node.getAttribute('aria-label') ?? '').toLowerCase();
      const own = (node.innerText ?? '').toLowerCase();
      return label.includes(lowered) || own.includes(lowered);
    });
    if (matches.length === 0) {
      return false;
    }

    const isInteractive = (node: HTMLElement): boolean =>
      node.getAttribute('role') === 'button' ||
      node.tagName === 'A' ||
      node.tagName === 'BUTTON' ||
      node.hasAttribute('tabindex') ||
      node.hasAttribute('flt-tappable');

    // Prefer the most specific interactive node (fewest descendants); fall
    // back to the most specific matching node of any kind.
    const specificity = (node: HTMLElement): number =>
      node.querySelectorAll('*').length;
    const interactive = matches
      .filter(isInteractive)
      .sort((a, b) => specificity(a) - specificity(b));
    const target =
      interactive[0] ??
      [...matches].sort((a, b) => specificity(a) - specificity(b))[0];

    target.click();
    return true;
  }, text);
}

/** Collects all text exposed through the Flutter accessibility tree. */
export async function accessibleText(page: Page): Promise<string> {
  return page.evaluate(() => {
    const host = document.querySelector('flt-semantics-host');
    if (!host) {
      return '';
    }
    const parts: string[] = [];
    const hostText = (host as HTMLElement).innerText;
    if (hostText) {
      parts.push(hostText);
    }
    host.querySelectorAll('[aria-label]').forEach((el) => {
      const label = el.getAttribute('aria-label');
      if (label) {
        parts.push(label);
      }
    });
    return parts.join('\n');
  });
}
