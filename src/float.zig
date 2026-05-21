pub const epsilon: f64 = 0.00001;

pub fn equal(a: f64, b: f64) bool {
    return @abs(a - b) < epsilon;
}

pub fn lessThan(a: f64, b: f64) bool {
    return a < b - epsilon;
}

pub fn lessThanOrEqual(a: f64, b: f64) bool {
    return a < b or equal(a, b);
}

pub fn greaterThan(a: f64, b: f64) bool {
    return a > b + epsilon;
}

pub fn greaterThanOrEqual(a: f64, b: f64) bool {
    return a > b or equal(a, b);
}
