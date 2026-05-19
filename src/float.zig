pub const epsilon: f64 = 0.00001;

pub fn equal(a: f64, b: f64) bool {
    return @abs(a - b) < epsilon;
}
