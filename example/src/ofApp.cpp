#include "ofApp.h"

//--------------------------------------------------------------
void ofApp::setup() {
	ofSetFrameRate(60);
	splat.setup("scene.ply", 0.0f, 0.0f);
}

//--------------------------------------------------------------
void ofApp::update() {
	splat.update();
}

//--------------------------------------------------------------
void ofApp::draw() {
	splat.draw();
}
