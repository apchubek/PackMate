import * as dotenv from "dotenv";
dotenv.config();

import { setGlobalOptions } from "firebase-functions";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";
import axios from "axios";

// Set global options (such as maximum instances to avoid high costs)
setGlobalOptions({ maxInstances: 10 });

interface TripParams {
  destination: string;
  duration: number;
  activityType: string;
  season: string;
}

/**
 * Cloud Function to generate a simple trip packing list using OpenRouter API.
 */
export const generateTripList = onCall<TripParams>(async (request) => {
  logger.info("generateTripList function called", { data: request.data });

  const { destination, duration, activityType, season } = request.data;

  // Simple validation
  if (!destination || typeof duration !== "number") {
    throw new HttpsError(
      "invalid-argument",
      "The function must be called with destination (string) and " +
      "duration (number)."
    );
  }

  const apiKey = process.env.OPENROUTER_API_KEY;
  if (!apiKey) {
    logger.error("OPENROUTER_API_KEY is not defined in environment variables");
    throw new HttpsError(
      "failed-precondition",
      "OPENROUTER_API_KEY environment variable is missing."
    );
  }

  // Construct a prompt for the model
  const prompt =
    `Составь список из 3 вещей для поездки в ${destination} на ` +
    `${duration} дней. Сезон: ${season || "не указан"}, ` +
    `тип активности: ${activityType || "не указан"}.`;

  try {
    const response = await axios.post(
      "https://openrouter.ai/api/v1/chat/completions",
      {
        model: "openrouter/free",
        messages: [
          {
            role: "user",
            content: prompt,
          },
        ],
        max_tokens: 1000,
        temperature: 0.7
      },
      {
        headers: {
          "Authorization": `Bearer ${apiKey}`,
          "Content-Type": "application/json",
        },
      }
    );


    const reply = response?.data?.choices?.[0]?.message?.content;
    if (!reply) {
      logger.error("Invalid response from OpenRouter API", response?.data);
      throw new HttpsError(
        "internal",
        "Failed to receive a valid response from the generation model."
      );
    }

    return { result: reply };
  } catch (error: unknown) {
    logger.error("Error calling OpenRouter API", error);
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    const err = error as any;
    const errorMessage =
      err.response?.data?.error?.message ||
      err.message ||
      "Unknown error";
    throw new HttpsError(
      "internal",
      `Error during OpenRouter API call: ${errorMessage}`
    );
  }
});


