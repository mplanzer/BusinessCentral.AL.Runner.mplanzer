//! A host page with a part whose link value failed its validation (`open/failed_link.rs`). Entry points: `FailedLink`, field
//! `PageState::failed_link` (on the host); `LinkReopen`, field `PageState::link_reopen` (on the part).

use al_builtins::value::Value;

/// The failed link values of a host.
#[derive(Debug, Clone)]
pub struct FailedLink {
    /// The key of the host's row they failed on.
    pub host_key: Vec<Value>,
    pub scope: FailedLinkScope,
    /// The controls of the parts whose own link value failed.
    pub parts: Vec<usize>,
    /// The rows each of them had once its open was over: its own OnNewRecord may store its line.
    pub rows_at_open: Vec<(usize, i32)>,
    /// The merged tests pin this open (a Document): a call no cell has runs as usual. On another host it is refused.
    pub open_pinned: bool,
    /// The host field the test types into and the row before it, while it does.
    pub typing: Option<(usize, Vec<Value>)>,
    /// The test typed into a field of the host since.
    pub typed: bool,
    /// A save of the host failed with an error that leaves the edit (`Session::failed_save_beside_failed_link`).
    pub save_pending: bool,
    /// An error of a save of the host was swallowed by the rules of `open/failed_link.rs`, not by those of a page without a failed link
    /// value (`part_save_swallowed.rs`), which a form no cell has keeps.
    pub swallowed: bool,
    /// The rows whose last save OnModifyRecord answered false: the host's (`None`) or a part's.
    pub vetoed: Vec<Option<usize>>,
    /// The rows of parts that OnModifyRecord answered false for, by part and key: BC still shows the typed values there.
    pub veto_rows: Vec<(usize, Vec<Value>)>,
    /// The parts (their controls) that dropped a filter, a key or an order because the save of their row failed.
    pub lost_part_filters: Vec<usize>,
    /// The last call that stored the host's row took the focus to a part: the next edit is not held for Close.
    pub focus_moved: bool,
    /// What asks for the save of the host's row that runs now; `None`: a call on a part without a write to a row, or another step.
    pub save_asked: Option<SaveAsked>,
    /// BC read the failed parts again at a step since, the runner did not.
    pub read_again: bool,
    /// The save that a step of the test on the host asked for failed (`open/failed_link_steps.rs`).
    pub step_failed: bool,
    /// The test set a filter, key or order in such a step.
    pub filter_lost: bool,
    /// The parts whose typed row stays after a failed save, with its values.
    pub tried_parts: Vec<(usize, Vec<Value>)>,
    /// The parts among them whose own move asked for that save, so that the focus is still there; `true`: typed into again since.
    pub own_moves: Vec<(usize, bool)>,
}

impl FailedLink {
    /// The save of the row of `part` (`None`: of the host) ended; `vetoed`: OnModifyRecord answered false.
    pub fn note_veto(&mut self, part: Option<usize>, vetoed: bool) {
        self.vetoed.retain(|p| *p != part);
        if vetoed {
            self.vetoed.push(part);
        }
    }
}

/// How far the cells of `Assumption::PartLinkErrorSwallowed` reach on a host with a failed link value.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum FailedLinkScope {
    /// A Card or a Document whose other parts have a measured form (`Session::other_parts_measured`): every cell.
    Measured,
    /// Another page type: the open, Last and SetValue on the failed part.
    OpenOnly,
    /// A Document the merged tests pin, beside a part no cell has: Last and SetValue on the failed part, and nothing changes for
    /// the host and its other parts.
    AsBefore,
}

/// What asks for a save of the host's row, whose error BC swallows (`Session::failed_save_beside_failed_link`).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum SaveAsked {
    /// A write to a row of a part.
    PartWrite,
    /// `TestPage.Close()` of a page the test opened.
    Close,
    /// A call on the host that leaves its row where the save fails: a move, a filter, a key, an order, OK.
    HostStep,
    /// `GoToKey` or `GoToRecord` on the host, which still looks at the shown row.
    HostKey,
}

/// Whether a part with a failed link value opened its blank line again for another one the test typed on the host.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub enum LinkReopen {
    #[default]
    No,
    Running,
    Done,
}
