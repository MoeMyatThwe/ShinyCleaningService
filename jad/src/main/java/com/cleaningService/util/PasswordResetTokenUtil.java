/*
 * JAD-CA1
 * Class-DIT/FT/2A/23
 * Student Name:  Moe Myat Thwe
 * Admin No.: P2340362
 */

package com.cleaningService.util;

import java.nio.charset.StandardCharsets;

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;

import java.util.Base64;

public final class PasswordResetTokenUtil {

	private static final SecureRandom SECURE_RANDOM =
			new SecureRandom();

	private PasswordResetTokenUtil() {
		/*
		 * Prevent utility objects from being created.
		 */
	}

	/*
	 * Generate a secure random token that can be sent
	 * to the user through email.
	 */
	public static String generateToken() {

		byte[] randomBytes =
				new byte[32];

		SECURE_RANDOM.nextBytes(
				randomBytes);

		return Base64
				.getUrlEncoder()
				.withoutPadding()
				.encodeToString(
						randomBytes);
	}

	/*
	 * Store only the SHA-256 hash in the database.
	 */
	public static String hashToken(
			String token) {

		if (token == null
				|| token.trim().isEmpty()) {

			throw new IllegalArgumentException(
					"Reset token is required.");
		}

		try {
			MessageDigest digest =
					MessageDigest.getInstance(
							"SHA-256");

			byte[] hash =
					digest.digest(
							token.getBytes(
									StandardCharsets.UTF_8));

			StringBuilder hexadecimal =
					new StringBuilder();

			for (byte value : hash) {

				hexadecimal.append(
						String.format(
								"%02x",
								value));
			}

			return hexadecimal.toString();

		} catch (NoSuchAlgorithmException e) {

			throw new IllegalStateException(
					"SHA-256 is not available.",
					e);
		}
	}
}