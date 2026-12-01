interface Window {
  desktop?: {
    print(mode: "table" | "rounds"): Promise<void>;
  };
}
