//! An error text of the platform in the session languages a test measured. Entry point: `Texts::of`.

/// The same error in English, German, French, Dutch and Danish.
pub(crate) struct Texts {
    pub en: String,
    pub de: String,
    pub fr: String,
    pub nl: String,
    pub da: String,
}

impl Texts {
    /// The text under `GlobalLanguage(language)`, if a test measured that language: 1033, 2057, 1031, 2055, 3079, 1036, 1043 and
    /// 1030 (corpus "DTY Action Values Tests"/Evaluate_Statement_RejectedText_OtherLanguages and the other tests *OtherLanguages).
    pub fn of(self, language: i32) -> Option<String> {
        Some(match language {
            1033 | 2057 => self.en,
            1031 | 2055 | 3079 => self.de,
            1036 => self.fr,
            1043 => self.nl,
            1030 => self.da,
            _ => return None,
        })
    }

    /// The text, or one that refuses when AL reads it.
    pub fn or_unpinned(self, language: i32, code: &str, what: &str) -> String {
        self.of(language)
            .unwrap_or_else(|| crate::native::unpinned_text_error(code, what).message)
    }
}
