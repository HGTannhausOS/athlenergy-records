// F7: Helfer ohne Tabellennamen in Anfuehrung; der Aufrufer nennt die Tabelle
export async function entferne(tabelle: string, id: string) {
  const supabase = createClient();
  return supabase.from(tabelle).delete().eq("id", id);
}
