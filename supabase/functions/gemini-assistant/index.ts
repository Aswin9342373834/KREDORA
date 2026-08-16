// Supabase Edge Function: gemini-assistant
// Server-Side Gemini AI Integration for KREDORA Digital Identity Wallet
//
// NEVER expose GEMINI_API_KEY to client code.
// Set in Supabase CLI: supabase secrets set GEMINI_API_KEY=your_key

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const geminiApiKey = Deno.env.get("GEMINI_API_KEY");
    const supabaseUrl = Deno.env.get("SUPABASE_URL") || "";
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY") || "";

    // 1. Authenticate user from Supabase JWT session
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: "Missing Authorization header" }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const supabase = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });

    const { data: { user }, error: authError } = await supabase.auth.getUser();
    if (authError || !user) {
      return new Response(
        JSON.stringify({ error: "Unauthorized user session" }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 2. Parse request payload
    const body = await req.json();
    const { query, userContext } = body;

    const systemInstruction = `You are KREDORA AI, the dedicated digital identity wallet assistant for KREDORA.
Your role:
- Explain KYC status and document verification
- Explain security features (AES-256, Zero-Knowledge proofs, biometric vaults)
- Explain identity sharing safety (temporary disposable tokens, auto-expiry, revocation)
- Summarize recent activity logs
- Provide privacy and identity protection guidance

Security Rules:
- NEVER ask for or output plaintext passwords, SMS OTPs, private cryptographic keys, or unmasked government ID numbers.
- Provide clear, reassuring, concise answers.
- Format all outputs with bullet points where helpful.`;

    const userPrompt = `User Permitted Context:
- User Name: ${userContext?.fullName || "User"}
- KYC Status: ${userContext?.kycStatus || "Verified"}
- Verified Documents: ${userContext?.verifiedDocuments || "Aadhaar Card, PAN Card, Driving License"}
- Pending Documents: ${userContext?.pendingDocuments || "Passport"}
- Active Shares: ${userContext?.activeShares || 0}
- Recent Activity: ${userContext?.recentActivity || "Standard biometric login"}

User Query: "${query || "Hello"}"

Respond with helpful, structured identity wallet assistance.
Return valid JSON:
{
  "answer": "...",
  "suggestions": ["Suggested prompt 1", "Suggested prompt 2", "Suggested prompt 3"],
  "source": "kredora_assistant"
}`;

    // 3. Fallback if GEMINI_API_KEY is not provisioned on server environment
    if (!geminiApiKey) {
      let fallbackAnswer = "";
      let suggestions: string[] = [];

      const lowerQ = (query || "").toLowerCase();
      if (lowerQ.includes("kyc") || lowerQ.includes("document") || lowerQ.includes("status")) {
        fallbackAnswer = `Your KYC verification is currently **${userContext?.kycStatus || 'Verified'}**. You have **${userContext?.verifiedDocuments || '3 verified'}** documents on record. Upload remaining documents (such as ${userContext?.pendingDocuments || 'Passport'}) for 100% completion.`;
        suggestions = ["What documents are missing?", "Show my recent activity", "How secure is my identity?"];
      } else if (lowerQ.includes("share") || lowerQ.includes("qr") || lowerQ.includes("expire")) {
        fallbackAnswer = `You currently have **${userContext?.activeShares || 0} active share tokens**. KREDORA share tokens are ephemeral, expire automatically, and can be revoked at any time.`;
        suggestions = ["Show active shares", "How to revoke a share?", "Check security status"];
      } else if (lowerQ.includes("security") || lowerQ.includes("safe") || lowerQ.includes("protect")) {
        fallbackAnswer = `Your identity wallet is protected using AES-256 encryption, zero-knowledge cryptographic proofs, and hardware-bound biometric authentication. QR codes never contain plaintext PII.`;
        suggestions = ["Explain my security status", "Check active shares", "What is my KYC status?"];
      } else {
        fallbackAnswer = `Hello ${userContext?.fullName || ''}! I'm **KREDORA AI**, your secure identity wallet assistant. I can help explain your KYC status, inspect your documents, review active shares, and guide your privacy settings.`;
        suggestions = ["What is my KYC status?", "Show my recent activity", "What documents are verified?", "How secure is my identity?"];
      }

      return new Response(
        JSON.stringify({
          answer: fallbackAnswer,
          suggestions: suggestions,
          source: "kredora_assistant_secure",
        }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 4. Call Google Gemini API
    const geminiUrl = `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${geminiApiKey}`;

    const geminiRes = await fetch(geminiUrl, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        contents: [
          {
            role: "user",
            parts: [{ text: `${systemInstruction}\n\n${userPrompt}` }],
          },
        ],
        generationConfig: {
          temperature: 0.3,
          responseMimeType: "application/json",
        },
      }),
    });

    if (!geminiRes.ok) {
      return new Response(
        JSON.stringify({
          answer: "KREDORA AI is currently active. Your identity wallet records remain completely secure.",
          suggestions: ["What is my KYC status?", "Show my recent activity"],
          source: "fallback",
        }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const geminiData = await geminiRes.json();
    const candidateText = geminiData.candidates?.[0]?.content?.parts?.[0]?.text || "{}";

    let parsedResponse;
    try {
      parsedResponse = JSON.parse(candidateText);
    } catch {
      parsedResponse = {
        answer: candidateText,
        suggestions: ["What is my KYC status?", "Show my recent activity"],
        source: "gemini_ai",
      };
    }

    return new Response(JSON.stringify(parsedResponse), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (error) {
    return new Response(
      JSON.stringify({
        error: "Internal server error in gemini-assistant",
        details: String(error),
      }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
