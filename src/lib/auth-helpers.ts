/**
 * Maps a username to the internal internal_email format used by Supabase Auth
 * @param username The raw username entered by the user
 * @returns The internal email string (e.g., username@quizify.local)
 */
export function usernameToInternalEmail(username: string): string {
  const normalized = username.toLowerCase().trim();
  return `${normalized}@quizify.local`;
}

/**
 * Extracts the username from an internal email
 * @param email The internal email string
 * @returns The raw username
 */
export function internalEmailToUsername(email: string): string {
  return email.split('@')[0];
}
