//! How a part in the FactBoxes area was filled (`factbox_opens_for_view.rs`). Entry point: `FactboxView`, field
//! `PageState::factbox_view` (on the part).

/// Whether a part in the FactBoxes area was filled like a part of a host opened for view.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub enum FactboxView {
    #[default]
    No,
    /// It showed rows.
    Rows,
    /// It showed no row: its blank line ran once.
    Blank,
}
