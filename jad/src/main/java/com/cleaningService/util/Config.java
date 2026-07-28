/*
 * JAD-CA1
 * Class-DIT/FT/2A/23
 * Student Name: Thiri Lae Win, Moe Myat Thwe
 * Admin No.: P2340739, P2340362
 */

package com.cleaningService.util;

import java.io.File;

import io.github.cdimascio.dotenv.Dotenv;

public final class Config {

	private static final Dotenv DOTENV =
			loadDotenv();

	private Config() {
		/*
		 * Prevent Config objects from being created.
		 */
	}

	public static final String DB_URL =
			getRequiredValue(
					"DB_URL");

	public static final String DB_USER =
			getRequiredValue(
					"DB_USER");

	public static final String DB_PASSWORD =
			getRequiredValue(
					"DB_PASSWORD");

	public static final String STRIPE_SECRET_KEY =
			getRequiredValue(
					"STRIPE_SECRET_KEY");

	public static final String STRIPE_PUBLISHABLE_KEY =
			getRequiredValue(
					"STRIPE_PUBLISHABLE_KEY");

	public static final String MAIL_USERNAME =
			getRequiredValue(
					"MAIL_USERNAME");

	public static final String MAIL_APP_PASSWORD =
			getRequiredValue(
					"MAIL_APP_PASSWORD");

	public static final String MAIL_FROM_NAME =
			getOptionalValue(
					"MAIL_FROM_NAME",
					"Shiny Home Services");

	/*
	 * Load .env from the folder provided through:
	 *
	 * -DDOTENV_DIR=C:\...\jad-assignment\jad
	 *
	 * If DOTENV_DIR is not provided, try common
	 * development locations.
	 */
	private static Dotenv loadDotenv() {

		String configuredDirectory =
				System.getProperty(
						"DOTENV_DIR");

		if (isBlank(
				configuredDirectory)) {

			configuredDirectory =
					System.getenv(
							"DOTENV_DIR");
		}

		if (!isBlank(
				configuredDirectory)) {

			File environmentFile =
					new File(
							configuredDirectory,
							".env");

			System.out.println(
					"Looking for .env at: "
					+ environmentFile
							.getAbsolutePath());

			System.out.println(
					".env exists: "
					+ environmentFile.isFile());

			return Dotenv
					.configure()
					.directory(
							configuredDirectory)
					.filename(
							".env")
					.ignoreIfMalformed()
					.ignoreIfMissing()
					.load();
		}

		String userDirectory =
				System.getProperty(
						"user.dir");

		File nestedEnvironmentFile =
				new File(
						userDirectory,
						"jad/.env");

		if (nestedEnvironmentFile
				.isFile()) {

			System.out.println(
					"Loading .env from: "
					+ nestedEnvironmentFile
							.getAbsolutePath());

			return Dotenv
					.configure()
					.directory(
							nestedEnvironmentFile
								.getParentFile()
								.getAbsolutePath())
					.filename(
							".env")
					.ignoreIfMalformed()
					.load();
		}

		File rootEnvironmentFile =
				new File(
						userDirectory,
						".env");

		if (rootEnvironmentFile
				.isFile()) {

			System.out.println(
					"Loading .env from: "
					+ rootEnvironmentFile
							.getAbsolutePath());

			return Dotenv
					.configure()
					.directory(
							rootEnvironmentFile
								.getParentFile()
								.getAbsolutePath())
					.filename(
							".env")
					.ignoreIfMalformed()
					.load();
		}

		System.err.println(
				"No .env file was found.");

		System.err.println(
				"Current working directory: "
				+ userDirectory);

		System.err.println(
				"Configure DOTENV_DIR in the TomEE VM arguments.");

		return Dotenv
				.configure()
				.ignoreIfMalformed()
				.ignoreIfMissing()
				.load();
	}

	private static String getRequiredValue(
			String variableName) {

		/*
		 * Production environment variable.
		 */
		String value =
				System.getenv(
						variableName);

		/*
		 * Eclipse/TomEE VM argument.
		 */
		if (isBlank(value)) {

			value =
					System.getProperty(
							variableName);
		}

		/*
		 * Local .env file.
		 */
		if (isBlank(value)
				&& DOTENV != null) {

			value =
					DOTENV.get(
							variableName);
		}

		if (isBlank(value)) {

			throw new IllegalStateException(
					variableName
					+ " is missing.");
		}

		return value.trim();
	}

	private static String getOptionalValue(
			String variableName,
			String defaultValue) {

		String value =
				System.getenv(
						variableName);

		if (isBlank(value)) {

			value =
					System.getProperty(
							variableName);
		}

		if (isBlank(value)
				&& DOTENV != null) {

			value =
					DOTENV.get(
							variableName);
		}

		if (isBlank(value)) {

			return defaultValue;
		}

		return value.trim();
	}

	private static boolean isBlank(
			String value) {

		return value == null
				|| value.trim().isEmpty();
	}
}