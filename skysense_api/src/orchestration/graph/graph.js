/**
 * =============================================================
 * FILE:    src/orchestration/graph/graph.js
 * PURPOSE: LangGraph Compilation & Definition
 * =============================================================
 * This file acts as the blueprint for the orchestration graph.
 * It imports the State definition, all Nodes, and all Edges,
 * and wires them together into a StateGraph. Calling .compile()
 * produces a runnable workflow object.
 * =============================================================
 */
const { StateGraph, START, END } = require('@langchain/langgraph');
const { GraphState } = require('./state');

// Import Nodes
const analyzeIntentNode = require('./nodes/analyzeIntent.node');
const fetchWeatherNode = require('./nodes/fetchWeather.node');
const performRagNode = require('./nodes/performRag.node');
const generateAnswerNode = require('./nodes/generateAnswer.node');

// Import Edges
const routeIntentEdge = require('./edges/routeIntent.edge');

/**
 * Build and compile the LangGraph for the SkySense Chatbot.
 */
function buildGraph() {
  const workflow = new StateGraph(GraphState)
    // 1. Add all nodes
    .addNode('analyzeIntent', analyzeIntentNode)
    .addNode('fetchWeather', fetchWeatherNode)
    .addNode('performRag', performRagNode)
    .addNode('generateAnswer', generateAnswerNode)

    // 2. Define the flow starting point
    .addEdge(START, 'analyzeIntent')

    // 3. Add conditional routing after intent analysis
    .addConditionalEdges('analyzeIntent', routeIntentEdge, {
      fetchWeather: 'fetchWeather',
      performRag: 'performRag',
      generateAnswer: 'generateAnswer'
    })

    // 4. No matter which data node runs, they all flow into generateAnswer
    .addEdge('fetchWeather', 'generateAnswer')
    .addEdge('performRag', 'generateAnswer')

    // 5. End the graph after generating the answer
    .addEdge('generateAnswer', END);

  return workflow.compile();
}

module.exports = buildGraph();
