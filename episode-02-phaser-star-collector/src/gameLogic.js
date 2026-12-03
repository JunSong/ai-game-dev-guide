export const TOTAL_STARS = 5;

export function collectStar(current, total = TOTAL_STARS) {
  return Math.min(current + 1, total);
}

export function canFinish(collected, total = TOTAL_STARS) {
  return collected >= total;
}

export function horizontalVelocity({ left, right }, speed = 230) {
  if (left === right) return 0;
  return left ? -speed : speed;
}
