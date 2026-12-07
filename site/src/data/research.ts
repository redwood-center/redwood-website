// The Center's research areas, after the old site's Research page (most text is quoted from it). The homepage shows
// `name` + `tagline`; the Research page shows `name`, `tagline`, `summary` (HTML paragraphs), then a "Read more" line
// built from `more` (links) and `topics` (links to the papers page with that topic highlighted on the map).
import { url } from '../lib/url';

// Plain text (page descriptions) and HTML (on-page, with emphasis).
export const mission =
  'We aim to develop a first-principles, quantitative science of how intelligence is learned, represented, interpreted, computed, and organized in brains and machines.';
export const missionHtml =
  'We aim to develop a <em>first-principles, quantitative science</em> of how intelligence is <em>learned, represented, interpreted, computed, and organized</em> in brains and machines.';

type Link = { label: string; url: string };
type Topic = { key: string; label: string }; // key: a paper topic (lib/topics.ts); label: how the sentence names it

export const pillars: {
  id: string;
  name: string;
  tagline: string;
  summary: string[];
  more: Link[];
  topics: Topic[];
}[] = [
  {
    id: 'sensory-coding',
    name: 'Sensory coding and perception',
    tagline: 'How do animals build a model of the world from sensory information?',
    summary: [
      'The process of perception requires an animal to integrate sensory information from a variety of organs in order to build a model of the world sufficient for survival. The signals from each of these senses possess somewhat specific statistical structure – a core theory in sensory neuroscience is that neurons adapt on a range of timescales to the structure in these signals. We work on both the characterization of natural signals and on developing models of sensory neural coding that can learn representations from data. Our efforts have focused primarily on unsupervised learning using principles of sparse coding and information theory. We are particularly interested in the roles of feedback and hierarchy in building representations of sensory data. While some theories of sensory coding are fairly general, the majority of our past and present work in this area has focused on models of the visual and auditory system.',
      'Much of the past work on perception has carried with it the implicit assumption of a passive observer collecting sensory information from the world. This reductionist approach, while valuable, leaves out a key functionality of biological visual systems which may be critical to understanding it as a whole – i.e., the purposeful and active acquisition of information about the world through eye, head and body movements. As these movements occur, the information acquired from different fixations must somehow be assimilated and stored in working memory in order to enable actions that go beyond simple reflexes based on the immediate input.',
    ],
    more: [],
    topics: [
      { key: 'vision', label: 'vision science' },
      { key: 'representation', label: 'sparse coding' },
    ],
  },
  {
    id: 'learning-mechanics',
    name: 'Learning mechanics',
    tagline: 'How do neural networks learn?',
    summary: [
      'One long-standing research direction within theoretical neuroscience is the study of networks of artificial neurons which capture at some level the properties of neurons measured in real brains. This allows us to both investigate what kinds of tasks these networks are good at performing and also what might be missing from our current models. Over the past decade there has been a growing acceptance of the amazing capabilities of neural network models as general computational objects that can learn to represent and store patterns found in data from a wide variety of natural signals. While the applications of these models are compelling, we are far more interested in why these systems behave the way they do. We are attacking this question using ideas from random matrix theory, dynamical systems theory, and statistical mechanics.',
    ],
    more: [
      { label: 'learningmechanics.pub', url: 'https://learningmechanics.pub/' },
      { label: 'Data Structure, Symmetries, and Neural Network Representations', url: url('blog/data-structure-symmetries-representations/') },
    ],
    topics: [{ key: 'learning-mech', label: 'learning mechanics' }],
  },
  {
    id: 'superposition',
    name: 'Computing in superposition',
    tagline: 'How does one compute with distributed representations?',
    summary: [
      'Several current projects at the Redwood Center are investigating theories of computation that utilize high-dimensional vectors as the atomic unit of representation. Whereas a modern computing architecture operates on 32 or 64 bit words, our theories rely on words that are 1000 or more bits long. Furthermore, information is distributed evenly across all the bits in a given word – systems that utilize this kind of representation exhibit behavior that is robust to significant perturbations to the underlying words. Models of vector symbolic algebra define a mathematical formalism for computing with these high-dimensional distributed representations and can be understood as abstractions of certain properties of real neural systems. What interests us about this work from a neuroscience perspective is that it represents an example of how high-dimensional distributed representations like those found in the brain might be able to support robust symbolic computation.',
      'This research also demonstrates a new paradigm for computing that may address challenges posed by the end of Moore’s Law. We think this may be a path towards building the next generation of computing hardware.',
    ],
    more: [{ label: 'Hyperdimensional computing', url: 'https://en.wikipedia.org/wiki/Hyperdimensional_computing' }],
    topics: [
      { key: 'neuromorphic', label: 'neuromorphic computing' },
      { key: 'representation', label: 'sparse coding' },
    ],
  },
  {
    id: 'neural-data',
    name: 'Analysis of neural data',
    tagline: 'How can we draw meaningful conclusions from neural data?',
    summary: [
      'The quality and variety of neuroscience measurement techniques has dramatically improved over the last few decades and researchers now have access to huge multivariate neural datasets across a large range of spatial and temporal scales. Statistical methods for drawing meaningful conclusions from this data are still catching up to these innovations, and we are contributing to this effort. Our work is in both developing such methods and in applying them to the analysis of neural data, in particular in the hippocampus and visual cortex. Past work in this area has for example included an analysis of bi-modal firing behavior in thalamic relay cells, models of higher-order correlations within microcolumns in the primary visual cortex, and the discovery of place fields encoded by local field potential signals.',
    ],
    more: [],
    topics: [{ key: 'neuro-data', label: 'neural data' }],
  },
];
