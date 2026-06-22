export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[];

export type Database = {
  public: {
    Tables: {
      actions: {
        Row: {
          id: string;
          location_id: string;
          priority: Database["public"]["Enums"]["action_priority"];
          title: string;
          description: string | null;
          status: Database["public"]["Enums"]["action_status"];
          created_at: string;
          resolved_at: string | null;
        };
        Insert: {
          id?: string;
          location_id: string;
          priority: Database["public"]["Enums"]["action_priority"];
          title: string;
          description?: string | null;
          status?: Database["public"]["Enums"]["action_status"];
          created_at?: string;
          resolved_at?: string | null;
        };
        Update: {
          id?: string;
          location_id?: string;
          priority?: Database["public"]["Enums"]["action_priority"];
          title?: string;
          description?: string | null;
          status?: Database["public"]["Enums"]["action_status"];
          created_at?: string;
          resolved_at?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "actions_location_id_fkey";
            columns: ["location_id"];
            isOneToOne: false;
            referencedRelation: "locations";
            referencedColumns: ["id"];
          },
        ];
      };
      locations: {
        Row: {
          id: string;
          workspace_id: string;
          gbp_name: string;
          address: string | null;
          status: Database["public"]["Enums"]["location_status"];
          health_score: number;
          created_at: string;
        };
        Insert: {
          id?: string;
          workspace_id: string;
          gbp_name: string;
          address?: string | null;
          status?: Database["public"]["Enums"]["location_status"];
          health_score?: number;
          created_at?: string;
        };
        Update: {
          id?: string;
          workspace_id?: string;
          gbp_name?: string;
          address?: string | null;
          status?: Database["public"]["Enums"]["location_status"];
          health_score?: number;
          created_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "locations_workspace_id_fkey";
            columns: ["workspace_id"];
            isOneToOne: false;
            referencedRelation: "workspaces";
            referencedColumns: ["id"];
          },
        ];
      };
      workspace_users: {
        Row: {
          workspace_id: string;
          user_id: string;
          role: Database["public"]["Enums"]["workspace_role"];
          created_at: string;
        };
        Insert: {
          workspace_id: string;
          user_id: string;
          role?: Database["public"]["Enums"]["workspace_role"];
          created_at?: string;
        };
        Update: {
          workspace_id?: string;
          user_id?: string;
          role?: Database["public"]["Enums"]["workspace_role"];
          created_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "workspace_users_workspace_id_fkey";
            columns: ["workspace_id"];
            isOneToOne: false;
            referencedRelation: "workspaces";
            referencedColumns: ["id"];
          },
        ];
      };
      workspaces: {
        Row: {
          id: string;
          name: string;
          plan: Database["public"]["Enums"]["workspace_plan"];
          created_at: string;
        };
        Insert: {
          id?: string;
          name: string;
          plan?: Database["public"]["Enums"]["workspace_plan"];
          created_at?: string;
        };
        Update: {
          id?: string;
          name?: string;
          plan?: Database["public"]["Enums"]["workspace_plan"];
          created_at?: string;
        };
        Relationships: [];
      };
    };
    Views: Record<string, never>;
    Functions: {
      calculate_health_score: {
        Args: { p_location_id: string };
        Returns: number;
      };
      get_plan_location_limit: {
        Args: { p_plan: Database["public"]["Enums"]["workspace_plan"] };
        Returns: number;
      };
      get_plan_user_limit: {
        Args: { p_plan: Database["public"]["Enums"]["workspace_plan"] };
        Returns: number;
      };
    };
    Enums: {
      action_priority: "CRITICAL" | "WARNING" | "INFO";
      action_status: "PENDING" | "RESOLVED";
      location_status: "pending_setup" | "active" | "disconnected";
      workspace_plan: "starter" | "pro" | "agency";
      workspace_role: "owner" | "member";
    };
    CompositeTypes: Record<string, never>;
  };
};

export type Tables<T extends keyof Database["public"]["Tables"]> =
  Database["public"]["Tables"][T]["Row"];

export type TablesInsert<T extends keyof Database["public"]["Tables"]> =
  Database["public"]["Tables"][T]["Insert"];

export type TablesUpdate<T extends keyof Database["public"]["Tables"]> =
  Database["public"]["Tables"][T]["Update"];

export type Enums<T extends keyof Database["public"]["Enums"]> =
  Database["public"]["Enums"][T];
