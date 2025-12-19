/**
 * LLM client utilities for AI course generation using Google Gemini.
 */

import { VertexAI, GenerativeModel } from '@google-cloud/vertexai';

// Get project ID from environment or Firebase config
const getProjectId = (): string => {
  // Firebase Functions automatically sets GCLOUD_PROJECT
  if (process.env.GCLOUD_PROJECT) {
    return process.env.GCLOUD_PROJECT;
  }
  if (process.env.GCP_PROJECT) {
    return process.env.GCP_PROJECT;
  }
  throw new Error('GCP Project ID not configured');
};

// Vertex AI location - europe-west1 for EU data residency
const LOCATION = 'europe-west1';

// Gemini model to use
const MODEL_NAME = 'gemini-1.5-pro';

let vertexAI: VertexAI | null = null;
let generativeModel: GenerativeModel | null = null;

/**
 * Gets the Vertex AI client instance.
 */
function getVertexAI(): VertexAI {
  if (!vertexAI) {
    vertexAI = new VertexAI({
      project: getProjectId(),
      location: LOCATION,
    });
  }
  return vertexAI;
}

/**
 * Gets the Gemini generative model instance.
 */
function getModel(): GenerativeModel {
  if (!generativeModel) {
    generativeModel = getVertexAI().getGenerativeModel({
      model: MODEL_NAME,
    });
  }
  return generativeModel;
}

/**
 * Sends a message to Gemini and returns the response.
 */
export async function sendMessage(
  systemPrompt: string,
  userMessage: string,
  maxTokens: number = 4096
): Promise<string> {
  const model = getModel();

  const response = await model.generateContent({
    contents: [
      {
        role: 'user',
        parts: [{ text: userMessage }],
      },
    ],
    systemInstruction: systemPrompt,
    generationConfig: {
      maxOutputTokens: maxTokens,
      temperature: 0.7,
    },
  });

  const result = response.response;

  // Extract text from response
  const text = result.candidates?.[0]?.content?.parts?.[0]?.text;
  if (!text) {
    throw new Error('No text response from Gemini');
  }

  return text;
}

/**
 * Sends a message with JSON output mode for structured responses.
 */
export async function sendMessageForJSON<T>(
  systemPrompt: string,
  userMessage: string,
  maxTokens: number = 4096
): Promise<T> {
  const model = getModel();

  const response = await model.generateContent({
    contents: [
      {
        role: 'user',
        parts: [{ text: userMessage }],
      },
    ],
    systemInstruction: systemPrompt + '\n\nRespond with valid JSON only, no markdown code blocks.',
    generationConfig: {
      maxOutputTokens: maxTokens,
      temperature: 0.7,
      responseMimeType: 'application/json',
    },
  });

  const result = response.response;

  const text = result.candidates?.[0]?.content?.parts?.[0]?.text;
  if (!text) {
    throw new Error('No text response from Gemini');
  }

  // Parse JSON response
  try {
    return JSON.parse(text) as T;
  } catch {
    // Try to extract JSON from response if it has markdown code blocks
    const jsonMatch = text.match(/```(?:json)?\s*([\s\S]*?)```/);
    if (jsonMatch) {
      return JSON.parse(jsonMatch[1].trim()) as T;
    }
    throw new Error(`Failed to parse JSON response: ${text.substring(0, 200)}`);
  }
}
