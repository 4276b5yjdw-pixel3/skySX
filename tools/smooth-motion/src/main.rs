//! `smooth-motion <exe> on|off|status`: NVIDIA Smooth Motion for one executable, so that a copy
//! of victory.exe (`victory-sm.exe`) can have it and victory.exe not, to compare the two.
//!
//! The official way is the NVIDIA app (Graphics > Program settings > the executable > Smooth
//! Motion); NVIDIA documents no API for it on Windows. This writes the setting ids NVIDIA Profile
//! Inspector uses, which NVIDIA may change.

mod nvapi;

use std::process::ExitCode;

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let (Some(exe), Some(what)) = (args.first(), args.get(1)) else {
        eprintln!("usage: smooth-motion <exe name, e.g. victory-sm.exe> on|off|status");
        return ExitCode::from(2);
    };
    let done = match what.as_str() {
        "on" => nvapi::set(exe, true),
        "off" => nvapi::set(exe, false),
        "status" => nvapi::get(exe).map(|state| match state {
            Some(true) => format!("{exe}: Smooth Motion on"),
            Some(false) => format!("{exe}: Smooth Motion off"),
            None => format!("{exe}: no setting (driver default, off)"),
        }),
        _ => Err(format!("unknown action '{what}': on, off or status")),
    };
    match done {
        Ok(text) => {
            println!("{text}");
            ExitCode::SUCCESS
        }
        Err(error) => {
            eprintln!("smooth-motion: {error}");
            ExitCode::FAILURE
        }
    }
}
