// Types mirror the backend Pydantic schemas (and the iOS Place model).
export type Cuisine = string;

export type ReelSource = "tiktok" | "reels";

export interface Dish {
  id: string;
  name: string;
  description: string;
  priceCents: number | null;
  currency: string;
  imageURL: string | null;
  praiseQuote: string | null;
  recommendationStrength: number;
}

export interface Reel {
  id: string;
  source: ReelSource;
  externalURL: string;
  thumbnailURL: string;
  authorHandle: string;
  authorDisplayName: string;
  caption: string;
  viewCount: number;
  likeCount: number;
  postedAt: string;
  aiSummary: string;
  mentionedDishIDs: string[];
}

export interface Place {
  id: string;
  name: string;
  address: string;
  neighborhood: string;
  latitude: number;
  longitude: number;
  cuisines: Cuisine[];
  priceTier: 1 | 2 | 3 | 4;
  heroImageURL: string;
  images: string[];
  rating: number;
  socialMentions: number;
  trendScore: number;
  summary: string;
  recommendedBy: string[];
  openingHoursToday: string;
  reels: Reel[];
  dishes: Dish[];
  isFeatured?: boolean;
  featuredPlan?: "featured" | "spotlight" | null;
}

export type AccountType = "user" | "business";

export interface User {
  id: string;
  email: string;
  display_name: string;
  account_type: AccountType;
  created_at: string;
}

export type BusinessPlan = "listed" | "featured" | "spotlight";
export type SubscriptionStatus =
  | "none"
  | "trialing"
  | "active"
  | "past_due"
  | "canceled"
  | "incomplete";

export interface BusinessProfile {
  user_id: string;
  business_name: string;
  contact_phone: string | null;
  contact_email: string | null;
  website: string | null;
  claimed_place_id: string | null;
  plan: BusinessPlan;
  subscription_status: SubscriptionStatus;
  current_period_end: string | null;
  created_at: string;
}

export interface TokenResponse {
  access_token: string;
  refresh_token: string;
  token_type: "bearer";
  expires_in: number;
}
